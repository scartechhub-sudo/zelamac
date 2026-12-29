// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation

/// What ZelaMac adds or changes, checked with real files in a folder of its own.
enum ZelaMacTests {
    static func run(_ suite: TestSuite) {
        identity(suite)
        do { try tidy(suite) } catch { suite.expect(false, "tidying threw \(error)") }
    }

    private static func identity(_ suite: TestSuite) {
        let windows = FeaturePreset.allCases.first { $0.rawValue == "windows" }
        suite.expect(windows != nil && windows?.features.contains(.windowMaximizer) == false,
                     "no preset turns the green button into something other than full screen")
        suite.expect(Defaults.registeredDefaults[DefaultsKey.windowMaximizeEnabled] as? Bool == false,
                     "the green button is macOS full screen by default")
        suite.expect(!AppInfo.hasDeveloperID, "without a Developer ID, fan control and self-installing updates stay off")
        for (a, b) in zip(texts(.portuguese), texts(.english)) {
            suite.expect(!a.value.isEmpty && !b.value.isEmpty, "\(a.label) has text in both languages")
            suite.expect(TestFormat.parse(a.value)?.arguments == TestFormat.parse(b.value)?.arguments,
                         "\(a.label) takes the same values in both languages")
        }
    }

    private static func texts(_ strings: AssistantStrings) -> [(label: String, value: String)] {
        Mirror(reflecting: strings).children.map { ($0.label ?? "", $0.value as? String ?? "") }
    }

    private static func tidy(_ suite: TestSuite) throws {
        let fm = FileManager.default
        let dir = fm.temporaryDirectory.appendingPathComponent("zelamac-tests-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: dir) }
        try fm.createDirectory(at: dir.appendingPathComponent("sub"), withIntermediateDirectories: true)
        func make(_ n: String, _ s: String) { try! Data(s.utf8).write(to: dir.appendingPathComponent(n)) }
        make("a.pdf", "same"); make("a (1).pdf", "same"); make("a (2).pdf", "same"); make("b.pdf", "diff")
        make("~$doc.docx", "lock"); make("~$big.docx", String(repeating: "x", count: 9000))
        make("app.dmg", "dmg"); make("empty1.txt", ""); make("empty2.txt", ""); make("sub/a.pdf", "same")
        try fm.createSymbolicLink(at: dir.appendingPathComponent("link.pdf"), withDestinationURL: dir.appendingPathComponent("a.pdf"))
        let s = TidySettings()
        suite.expect(try DownloadsTidyEngine.scan(folder: dir, settings: s).isEmpty, "fresh copies are left alone for 10 minutes")
        let today = try DownloadsTidyEngine.scan(folder: dir, settings: s, now: Date().addingTimeInterval(700))
        suite.expect(Set(today.map { $0.url.lastPathComponent }) == ["a (1).pdf", "a (2).pdf"], "today: only exact copies, original kept")
        suite.expect(today.allSatisfy { $0.keeper?.lastPathComponent == "a.pdf" }, "keeper is the clean name")
        let later = try DownloadsTidyEngine.scan(folder: dir, settings: s, now: Date().addingTimeInterval(31 * 86400))
        let by = Dictionary(grouping: later, by: \.rule).mapValues { Set($0.map { $0.url.lastPathComponent }) }
        suite.expect(by[.oldPDF] == ["b.pdf"], "old PDFs after 30 days, never the last copy together with the others")
        suite.expect(by[.officeLock] == ["~$doc.docx"], "small lock file only")
        suite.expect(by[.oldInstaller] == ["app.dmg"], "old installer")
        suite.expect(!later.contains { $0.url.lastPathComponent.contains("link") || $0.url.path.contains("/sub/") }, "no links or subfolders")
        // changed after scan
        make("a (2).pdf", "edited since")
        suite.expect(try DownloadsTidyEngine.trash(today.first { $0.url.lastPathComponent == "a (2).pdf" }!, folder: dir) == nil, "changed file stays")
        let f = today.first { $0.url.lastPathComponent == "a (1).pdf" }!
        suite.expect(try DownloadsTidyEngine.trash(f, folder: dir.appendingPathComponent("sub")) == nil, "outside folder refused")
        let r = try DownloadsTidyEngine.trash(f, folder: dir)!
        suite.expect(!fm.fileExists(atPath: f.url.path) && fm.fileExists(atPath: r.trashPath), "moved to Trash")
        try DownloadsTidyEngine.restore(r)
        suite.expect(fm.fileExists(atPath: f.url.path) && !fm.fileExists(atPath: r.trashPath), "undo restores")
        let r2 = try DownloadsTidyEngine.trash(f, folder: dir)
        if let r2 { make("a (1).pdf", "newcomer"); suite.expect((try? DownloadsTidyEngine.restore(r2)) == nil, "undo never overwrites")
            try fm.removeItem(atPath: r2.trashPath) } else { suite.expect(false, "second trash") }
        // keeper gone
        make("k.pdf", "kk"); make("k (1).pdf", "kk")
        let k = try DownloadsTidyEngine.scan(folder: dir, settings: s, now: Date().addingTimeInterval(700)).first { $0.url.lastPathComponent == "k (1).pdf" }!
        try fm.removeItem(at: dir.appendingPathComponent("k.pdf"))
        suite.expect(try DownloadsTidyEngine.trash(k, folder: dir) == nil, "last copy is never trashed")
        try records(suite, dir, make)
        suite.expect(DownloadsTidyEngine.looksLikeCopy(URL(fileURLWithPath: "/x/foto cópia.png")), "pt-BR copy name")
    }

    /// The keeper's age, the log written before each move, and undoing the
    /// right file.
    private static func records(_ suite: TestSuite, _ dir: URL, _ make: (String, String) -> Void) throws {
        let fm = FileManager.default, s = TidySettings()
        make("r.pdf", "rr"); make("r (1).pdf", "rr")
        let day = Date().addingTimeInterval(40 * 86_400)
        let copy = try DownloadsTidyEngine.scan(folder: dir, settings: s, now: day)
            .first { $0.url.lastPathComponent == "r (1).pdf" }!
        var written: TidyRecord?
        suite.expect(try DownloadsTidyEngine.trash(copy, folder: dir, willMove: { _ in false }) == nil
                     && fm.fileExists(atPath: copy.url.path), "a file stays when its record cannot be saved")
        let record = try DownloadsTidyEngine.trash(copy, folder: dir, now: day, willMove: {
            written = $0
            return fm.fileExists(atPath: copy.url.path)
        })!
        suite.expect(written?.pending == true && written?.id == record.id && !record.pending,
                     "the record is saved before the file moves")

        func names(_ log: TidyLog, _ now: Date) throws -> Set<String> {
            Set(try DownloadsTidyEngine.scan(folder: dir, settings: s, keptSince: log.keptSince, now: now)
                .map { $0.url.lastPathComponent })
        }
        let log = TidyLog(records: [record])
        suite.expect(!(try names(log, day.addingTimeInterval(86_400)).contains("r.pdf")),
                     "the copy that stayed does not leave the next day for being old")
        suite.expect(try names(log, day.addingTimeInterval(31 * 86_400)).contains("r.pdf"),
                     "it counts as old again after the chosen time")

        // The app stopped after moving, and before moving.
        var stopped = TidyLog(records: [written!])
        stopped.settle()
        suite.expect(stopped.records.count == 1 && !stopped.records[0].pending, "a move cut short after the fact can be undone")
        try DownloadsTidyEngine.restore(record)
        stopped = TidyLog(records: [written!])
        stopped.settle()
        suite.expect(stopped.records.isEmpty, "a move that never happened leaves no record")

        let again = try DownloadsTidyEngine.trash(copy, folder: dir)!
        let moved = again.trashPath + ".moved"
        try fm.moveItem(atPath: again.trashPath, toPath: moved)
        try Data("zz".utf8).write(to: URL(fileURLWithPath: again.trashPath))
        suite.expect((try? DownloadsTidyEngine.restore(again)) == nil && !fm.fileExists(atPath: again.originalPath),
                     "undo never brings back another file with the same name")
        try fm.removeItem(atPath: again.trashPath)
        try fm.removeItem(atPath: moved)

        let good = String(decoding: try JSONEncoder().encode(record), as: UTF8.self)
        let mixed = #"{"records":[{"rule":"future"},"# + good + #"],"excluded":["/x"]}"#
        let read = try JSONDecoder().decode(TidyLog.self, from: Data(mixed.utf8))
        suite.expect(read.records == [record] && read.excluded == ["/x"], "one unreadable entry does not lose the others")
    }
}
