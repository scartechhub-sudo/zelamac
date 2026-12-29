// SPDX-License-Identifier: GPL-3.0-or-later

import CoreServices
import CryptoKit
import Foundation

/// Finds disposable files at the top level of one folder and moves them to the
/// Trash. It never deletes anything permanently and never follows links or
/// enters subfolders.
enum TidyRule: String, Codable, CaseIterable, Identifiable {
    case duplicate, officeLock, oldPDF, oldInstaller
    var id: String { rawValue }
}

struct TidySettings: Equatable {
    /// Only rules that lose nothing run by themselves at first: a duplicate
    /// always leaves an identical file behind and a lock file has no content.
    static let defaultAutomaticRules: Set<TidyRule> = [.duplicate, .officeLock]
    static let pdfAgeChoices = [1, 3, 7, 14, 30, 60]

    var automatic: Set<TidyRule> = TidySettings.defaultAutomaticRules
    var pdfAgeDays = 30
    var installerAgeDays = 14
}

struct TidyFinding: Identifiable, Equatable {
    let url: URL
    let rule: TidyRule
    let size: Int64
    let inode: UInt64
    let modified: Date
    let ageDays: Int
    /// The identical file that stays, for duplicates only.
    let keeper: URL?
    var id: String { url.path }
}

struct TidyRecord: Codable, Identifiable, Equatable {
    let id: UUID
    /// The files that moved together, so one click undoes all of them.
    let batch: UUID
    let date: Date
    let originalPath: String
    var trashPath: String
    let rule: TidyRule
    let size: Int64
    let inode: UInt64
    /// The identical file that stayed, for duplicates only.
    let keeperPath: String?
    /// Written before the move and cleared after it. One still set at launch
    /// means the app stopped in between.
    var pending = false
    var restored = false
}

/// The record that undoes the moves. An entry this version cannot read is
/// skipped without losing the others.
struct TidyLog: Codable {
    var records: [TidyRecord] = []
    /// Files the person put back, never touched again.
    var excluded: [String] = []

    init(records: [TidyRecord] = [], excluded: [String] = []) {
        (self.records, self.excluded) = (records, excluded)
    }

    init(from decoder: Decoder) throws {
        struct Lossy: Decodable {
            let record: TidyRecord?
            init(from decoder: Decoder) { record = try? TidyRecord(from: decoder) }
        }
        let values = try decoder.container(keyedBy: CodingKeys.self)
        records = try values.decode([Lossy].self, forKey: .records).compactMap(\.record)
        excluded = try values.decode([String].self, forKey: .excluded)
    }

    /// Settles moves the app did not live to confirm: dropped when the file is
    /// still in place, otherwise kept with the place macOS normally gives it.
    mutating func settle() {
        records.removeAll { $0.pending && DownloadsTidyEngine.isSame(at: $0.originalPath, as: $0) }
        for index in records.indices { records[index].pending = false }
    }

    /// When a file last stood in for a copy that was removed. Its age counts
    /// from then, because that copy was the one downloaded or used recently.
    var keptSince: [String: Date] {
        records.reduce(into: [:]) { result, record in
            guard let path = record.keeperPath, !record.restored else { return }
            result[path] = max(result[path] ?? .distantPast, record.date)
        }
    }
}

enum DownloadsTidyEngine {
    private struct Entry {
        let url: URL
        let size: Int64
        let inode: UInt64
        let modified: Date
        let newest: Date
    }

    /// `st_flags` bit of a file whose content lives only in the cloud. Reading
    /// one would download it, so these are left alone.
    private static let dataless: UInt32 = 0x4000_0000
    private static let lockFileLimit: Int64 = 4096
    /// A copy made moments ago may still be in use, or still arriving.
    private static let duplicateQuiet: TimeInterval = 600

    static func scan(folder: URL, settings: TidySettings, keptSince: [String: Date] = [:],
                     now: Date = Date()) throws -> [TidyFinding] {
        let names = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        let entries = names.compactMap { entry(folder.appendingPathComponent($0)) }
        var claimed = Set<String>(), keepers = Set<String>()
        var result: [TidyFinding] = []

        func add(_ entry: Entry, _ rule: TidyRule, keeper: URL? = nil) {
            guard claimed.insert(entry.url.path).inserted else { return }
            result.append(TidyFinding(url: entry.url, rule: rule, size: entry.size, inode: entry.inode,
                                      modified: entry.modified, ageDays: age(entry, now), keeper: keeper))
        }

        for item in entries where item.url.lastPathComponent.hasPrefix("~$") {
            if item.size <= lockFileLimit, age(item, now) >= 1 { add(item, .officeLock) }
        }

        let visible = entries.filter { !$0.url.lastPathComponent.hasPrefix(".")
            && !$0.url.lastPathComponent.hasPrefix("~$") && $0.size > 0 }
        for sameSize in Dictionary(grouping: visible, by: \.size).values where sameSize.count > 1 {
            let hashed = sameSize.compactMap { item in digest(item.url).map { (item, $0) } }
            for group in Dictionary(grouping: hashed, by: \.1).values where group.count > 1 {
                let ordered = group.map(\.0).sorted(by: isBetterKeeper)
                for copy in ordered.dropFirst() where copy.inode != ordered[0].inode
                    && now.timeIntervalSince(copy.newest) >= duplicateQuiet {
                    add(copy, .duplicate, keeper: ordered[0].url)
                }
                // The last copy never leaves in the same pass as the others.
                keepers.insert(ordered[0].url.path)
            }
        }

        for item in visible where !keepers.contains(item.url.path) {
            if let since = keptSince[item.url.path],
               now.timeIntervalSince(since) < Double(max(1, settings.pdfAgeDays)) * 86_400 { continue }
            switch item.url.pathExtension.lowercased() {
            case "pdf" where age(item, now) >= max(1, settings.pdfAgeDays)
                && !openedRecently(item.url, days: settings.pdfAgeDays, now: now): add(item, .oldPDF)
            case "dmg", "pkg":
                if age(item, now) >= max(1, settings.installerAgeDays) { add(item, .oldInstaller) }
            default: break
            }
        }
        return result.sorted { ($0.rule.rawValue, $0.url.path) < ($1.rule.rawValue, $1.url.path) }
    }

    /// Checks the file again right before moving it: anything that changed since
    /// the scan stays where it is.
    /// `willMove` gets the record before anything moves; when it cannot save
    /// it, the file stays.
    static func trash(_ finding: TidyFinding, folder: URL, batch: UUID = UUID(), now: Date = Date(),
                      willMove: (TidyRecord) -> Bool = { _ in true }) throws -> TidyRecord? {
        guard finding.url.deletingLastPathComponent().standardizedFileURL.path == folder.standardizedFileURL.path,
              let current = entry(finding.url),
              current.inode == finding.inode, current.size == finding.size,
              current.modified == finding.modified
        else { return nil }
        if finding.rule == .duplicate {
            guard let keeper = finding.keeper, let kept = entry(keeper), kept.inode != current.inode,
                  let a = digest(keeper), let b = digest(finding.url), a == b
            else { return nil }
        }
        let expected = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".Trash").appendingPathComponent(finding.url.lastPathComponent)
        var record = TidyRecord(id: UUID(), batch: batch, date: now, originalPath: finding.url.path,
                                trashPath: expected.path, rule: finding.rule, size: finding.size,
                                inode: finding.inode, keeperPath: finding.keeper?.path, pending: true)
        guard willMove(record) else { return nil }
        var destination: NSURL?
        try FileManager.default.trashItem(at: finding.url, resultingItemURL: &destination)
        if let path = destination?.path { record.trashPath = path }
        record.pending = false
        return record
    }

    /// The very file that was recorded, not another one that took its name.
    static func isSame(at path: String, as record: TidyRecord) -> Bool {
        var info = stat()
        return lstat(path, &info) == 0 && UInt64(info.st_ino) == record.inode && info.st_size == record.size
    }

    /// Puts a file back. Never overwrites something that took its name.
    static func restore(_ record: TidyRecord) throws {
        guard isSame(at: record.trashPath, as: record) else { throw CocoaError(.fileNoSuchFile) }
        try FileManager.default.moveItem(atPath: record.trashPath, toPath: record.originalPath)
    }

    private static func entry(_ url: URL) -> Entry? {
        var info = stat()
        guard lstat(url.path, &info) == 0, info.st_mode & S_IFMT == S_IFREG,
              info.st_flags & dataless == 0 else { return nil }
        // iCloud empties its own Trash after 30 days on every device.
        guard !FileManager.default.isUbiquitousItem(at: url) else { return nil }
        let modified = Date(timeIntervalSince1970: TimeInterval(info.st_mtimespec.tv_sec)
            + TimeInterval(info.st_mtimespec.tv_nsec) / 1e9)
        // A file downloaded today can carry an old modification date.
        let added = (try? url.resourceValues(forKeys: [.addedToDirectoryDateKey]))?.addedToDirectoryDate
        return Entry(url: url, size: info.st_size, inode: UInt64(info.st_ino), modified: modified,
                     newest: max(modified, added ?? modified))
    }

    private static func age(_ entry: Entry, _ now: Date) -> Int {
        max(0, Int(now.timeIntervalSince(entry.newest) / 86_400))
    }

    /// Spotlight knows when a person last opened the document. The file's own
    /// access date would not do: reading it to compare copies changes that.
    private static func openedRecently(_ url: URL, days: Int, now: Date) -> Bool {
        guard let item = MDItemCreateWithURL(nil, url as CFURL),
              let used = MDItemCopyAttribute(item, kMDItemLastUsedDate) as? Date else { return false }
        return now.timeIntervalSince(used) < Double(max(1, days)) * 86_400
    }

    private static func isBetterKeeper(_ a: Entry, _ b: Entry) -> Bool {
        let (left, right) = (looksLikeCopy(a.url), looksLikeCopy(b.url))
        if left != right { return !left }
        if a.newest != b.newest { return a.newest < b.newest }
        return a.url.path < b.url.path
    }

    static func looksLikeCopy(_ url: URL) -> Bool {
        url.deletingPathExtension().lastPathComponent
            .range(of: #"( \(\d+\)| \d+| copy( \d+)?| cópia( \d+)?)$"#, options: .regularExpression) != nil
    }

    private static func digest(_ url: URL) -> Data? {
        guard let file = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? file.close() }
        var hash = SHA256()
        do {
            while let chunk = try autoreleasepool(invoking: { try file.read(upToCount: 1 << 20) }),
                  !chunk.isEmpty { hash.update(data: chunk) }
        } catch { return nil }
        return Data(hash.finalize())
    }
}
