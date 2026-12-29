// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import Combine

/// Runs the Downloads rules once a day, after the person turned them on, and
/// keeps the record that undoes them. Main thread only; files are touched on
/// `queue`.
final class DownloadsTidyService: ObservableObject {
    static let shared = DownloadsTidyService()

    private enum Key {
        static let enabled = "zelaTidyEnabled", rules = "zelaTidyRules"
        static let days = "zelaTidyPDFDays", lastRun = "zelaTidyLastRun"
    }
    static let maximumFiles = 50
    private static let maximumByHand = 300
    private static let maximumRecords = 1_000
    static let maximumBytes: Int64 = 2_000_000_000
    private static let interval: TimeInterval = 20 * 3_600

    /// Nil until the person asks to look: reading Downloads makes macOS ask for
    /// permission, which should answer a click rather than surprise anyone.
    @Published private(set) var findings: [TidyFinding]?
    @Published private(set) var records: [TidyRecord] = []
    @Published private(set) var isWorking = false
    @Published private(set) var cannotRead = false
    @Published private(set) var undoFailed = false
    /// The record could not be read or written. Nothing moves without one.
    @Published private(set) var logFailed = false
    @Published var enabled: Bool { didSet { defaults.set(enabled, forKey: Key.enabled) } }
    @Published var settings: TidySettings { didSet { save(settings) } }

    private let defaults = UserDefaults.standard
    private let queue = DispatchQueue(label: "app.zelamac.tidy", qos: .utility)
    private var excluded: Set<String> = []
    private var timer: Timer?

    private init() {
        enabled = defaults.bool(forKey: Key.enabled)
        var saved = TidySettings()
        if let rules = defaults.stringArray(forKey: Key.rules) {
            saved.automatic = Set(rules.compactMap(TidyRule.init(rawValue:)))
        }
        let days = defaults.integer(forKey: Key.days)
        if TidySettings.pdfAgeChoices.contains(days) { saved.pdfAgeDays = days }
        settings = saved
        guard let url = logURL, FileManager.default.fileExists(atPath: url.path) else { return }
        if let data = try? Data(contentsOf: url), var log = try? JSONDecoder().decode(TidyLog.self, from: data) {
            log.settle()
            records = log.records
            excluded = Set(log.excluded)
        } else {
            // It lists what must not be touched, so without it the daily run
            // stops until the person turns it on again. The file is kept aside.
            let aside = url.deletingLastPathComponent()
                .appendingPathComponent("tidy-log-\(Int(Date().timeIntervalSince1970)).broken.json")
            try? FileManager.default.moveItem(at: url, to: aside)
            enabled = false
            defaults.set(false, forKey: Key.enabled)
            logFailed = true
        }
    }

    private var folder: URL {
        FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")
    }
    private var logURL: URL? { PrivateFileStore.containerURL?.appendingPathComponent("tidy-log.json") }

    func start() {
        guard timer == nil else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 120) { [weak self] in self?.runIfDue() }
        let timer = Timer(timeInterval: 3_600, repeats: true) { [weak self] _ in self?.runIfDue() }
        timer.tolerance = 600
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func activate() {
        enabled = true
        run(automatic: true, rules: settings.automatic)
    }

    func scan() { work(rules: [], automatic: false) }

    /// A click on one group, after its files were listed.
    func trash(_ rule: TidyRule) { run(automatic: false, rules: [rule]) }

    func runNow() { run(automatic: true, rules: settings.automatic) }

    private func runIfDue() {
        guard enabled, Date().timeIntervalSince1970 - defaults.double(forKey: Key.lastRun) >= Self.interval
        else { return }
        run(automatic: true, rules: settings.automatic)
    }

    private func run(automatic: Bool, rules: Set<TidyRule>) {
        guard !isWorking else { return }
        if automatic { defaults.set(Date().timeIntervalSince1970, forKey: Key.lastRun) }
        work(rules: rules, automatic: automatic)
    }

    private func work(rules: Set<TidyRule>, automatic: Bool) {
        guard !isWorking else { return }
        isWorking = true
        undoFailed = false
        logFailed = false
        let (folder, settings, excluded, earlier) = (folder, settings, excluded, records)
        let officeIsOpen = Self.officeIsOpen
        let limit = automatic ? Self.maximumFiles : Self.maximumByHand
        queue.async {
            let since = TidyLog(records: earlier).keptSince
            let scanned = try? DownloadsTidyEngine.scan(folder: folder, settings: settings, keptSince: since)
                .filter { !excluded.contains($0.url.path) && !($0.rule == .officeLock && officeIsOpen) }
            let batch = UUID()
            var moved: [TidyRecord] = []
            var bytes: Int64 = 0
            var canLog = true
            for finding in scanned ?? [] where rules.contains(finding.rule) {
                guard canLog, moved.count < limit, !automatic || bytes + finding.size <= Self.maximumBytes
                else { continue }
                let record = try? DownloadsTidyEngine.trash(finding, folder: folder, batch: batch, willMove: { next in
                    canLog = self.write([next] + moved + earlier, excluded)
                    return canLog
                })
                if let record {
                    moved.insert(record, at: 0)
                    bytes += record.size
                }
            }
            // A failure here leaves the last move marked as pending, which the
            // next launch settles.
            if !moved.isEmpty, !self.write(moved + earlier, excluded) { canLog = false }
            let gone = Set(moved.map(\.originalPath))
            let left = scanned?.filter { !gone.contains($0.url.path) }
            DispatchQueue.main.async {
                self.logFailed = !canLog
                self.finish(left: left, moved: moved, automatic: automatic)
            }
        }
    }

    /// A `~$` file marks a document as open while Office runs.
    private static var officeIsOpen: Bool {
        let apps = ["com.microsoft.word", "com.microsoft.excel", "com.microsoft.powerpoint"]
        return NSWorkspace.shared.runningApplications.contains { apps.contains($0.bundleIdentifier?.lowercased() ?? "") }
    }

    private func finish(left: [TidyFinding]?, moved: [TidyRecord], automatic: Bool) {
        isWorking = false
        cannotRead = left == nil
        findings = left
        guard !moved.isEmpty else { return }
        records = Array((moved + records).prefix(Self.maximumRecords))
        if automatic {
            let s = AssistantStrings.current
            Notifier.post(title: AppInfo.name, body: String(
                format: s.moved, moved.count, Self.size(moved.reduce(0) { $0 + $1.size })))
        }
    }

    /// Puts files back and never touches those again.
    func restore(_ chosen: [TidyRecord]) {
        guard !isWorking else { return }
        isWorking = true
        queue.async {
            let back = chosen.filter { !$0.restored && (try? DownloadsTidyEngine.restore($0)) != nil }
            DispatchQueue.main.async {
                self.isWorking = false
                self.undoFailed = back.count < chosen.filter { !$0.restored }.count
                let ids = Set(back.map(\.id))
                for index in self.records.indices where ids.contains(self.records[index].id) {
                    self.records[index].restored = true
                }
                self.excluded.formUnion(back.map(\.originalPath))
                self.logFailed = !self.write(self.records, self.excluded)
            }
        }
    }

    /// The newest batch that can still be undone.
    var lastBatch: [TidyRecord] {
        guard let newest = records.first(where: { !$0.restored }) else { return [] }
        return records.filter { $0.batch == newest.batch && !$0.restored }
    }

    private func write(_ records: [TidyRecord], _ excluded: Set<String>) -> Bool {
        let log = TidyLog(records: Array(records.prefix(Self.maximumRecords)), excluded: excluded.sorted())
        guard let url = logURL, let data = try? JSONEncoder().encode(log),
              PrivateFileStore.createDirectory(at: url.deletingLastPathComponent()) else { return false }
        return PrivateFileStore.write(data, to: url)
    }

    private func save(_ settings: TidySettings) {
        defaults.set(settings.automatic.map(\.rawValue).sorted(), forKey: Key.rules)
        defaults.set(settings.pdfAgeDays, forKey: Key.days)
    }

    static func size(_ bytes: Int64) -> String { ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file) }
}
