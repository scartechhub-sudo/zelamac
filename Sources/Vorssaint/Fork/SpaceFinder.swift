// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation

/// Measures well-known folders that grow quietly.
/// It only measures: removing one is left to the person, in Finder.
struct SpaceItem: Identifiable, Equatable {
    let id: String
    let name: String
    let url: URL
    let bytes: Int64
}

enum SpaceFinder {
    static let known: [(id: String, name: String, path: String)] = [
        ("huggingface", "Hugging Face", ".cache/huggingface"),
        ("claude_vm", "Claude (VM)", "Library/Application Support/Claude/vm_bundles"),
        ("caches", "Caches", "Library/Caches"),
        ("npm", "npm", ".npm"),
        ("uv", "uv (Python)", ".cache/uv"),
        ("ollama", "Ollama", ".ollama/models"),
        ("xcode", "Xcode DerivedData", "Library/Developer/Xcode/DerivedData"),
        ("simulators", "iOS Simulator", "Library/Developer/CoreSimulator"),
        ("gradle", "Gradle", ".gradle/caches"),
        ("codex", "Codex", ".cache/codex-runtimes"),
        ("trash", "Lixeira / Trash", ".Trash"),
    ]
    static let minimum: Int64 = 300_000_000

    /// Blocks while `du` walks the folders; call it off the main thread.
    static func measure(home: URL = FileManager.default.homeDirectoryForCurrentUser) -> [SpaceItem] {
        known.compactMap { item in
            let url = home.appendingPathComponent(item.path)
            guard let bytes = size(url), bytes >= minimum else { return nil }
            return SpaceItem(id: item.id, name: item.name, url: url, bytes: bytes)
        }.sorted { $0.bytes > $1.bytes }
    }

    private static func size(_ url: URL) -> Int64? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        let process = Process(), output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/du")
        process.arguments = ["-skx", url.path]
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        process.qualityOfService = .utility
        guard (try? process.run()) != nil else { return nil }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        // du reports what it could read even when some subfolder is private.
        return String(decoding: data, as: UTF8.self).split(separator: "\t").first
            .flatMap { Int64($0) }.map { $0 * 1024 }
    }
}
