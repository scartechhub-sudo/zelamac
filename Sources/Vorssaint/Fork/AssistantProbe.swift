// SPDX-License-Identifier: GPL-3.0-or-later

import SwiftUI

/// Draws the AI tab to a picture, run with `ZelaMac --ai-preview out.png`.
/// `--ask` adds one real question to the person's own Claude. It only looks:
/// no file is moved and no setting is saved.
enum AssistantProbe {
    static let flag = "--ai-preview"

    static func runAndExit() -> Never {
        let arguments = CommandLine.arguments
        guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { exit(2) }
        let target = URL(fileURLWithPath: arguments[index + 1])
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)
        app.appearance = NSAppearance(named: arguments.contains("--dark") ? .darkAqua : .aqua)

        let model = AssistantModel.shared, tidy = DownloadsTidyService.shared
        let host = NSHostingView(rootView: AssistantSection(collapsible: false)
            .frame(width: 340).padding(12).background(Color(nsColor: .windowBackgroundColor)))
        let window = NSWindow(contentRect: .init(x: 0, y: 0, width: 364, height: 900),
                              styleMask: .borderless, backing: .buffered, defer: false)
        window.contentView = host

        model.refresh()
        tidy.scan()
        wait(15) { model.snapshot != nil && !tidy.isWorking }
        if arguments.contains("--ask") {
            let start = Date()
            model.ask()
            wait(AssistantClient.timeout + 5) { !model.isAsking }
            print("asked in \(Int(Date().timeIntervalSince(start)))s, failure: \(model.failure.map { "\($0)" } ?? "none")")
        }
        wait(1) { false }

        window.setContentSize(host.fittingSize)
        host.layoutSubtreeIfNeeded()
        guard let image = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { exit(1) }
        host.cacheDisplay(in: host.bounds, to: image)
        guard let data = image.representation(using: .png, properties: [:]),
              (try? data.write(to: target)) != nil else { exit(1) }
        print("claude found: \(model.hasClaude), size: \(host.bounds.size)")
        exit(model.failure == nil ? 0 : 1)
    }

    private static func wait(_ seconds: TimeInterval, until done: () -> Bool) {
        let end = Date().addingTimeInterval(seconds)
        while !done(), Date() < end { RunLoop.main.run(mode: .default, before: Date().addingTimeInterval(0.05)) }
    }
}
