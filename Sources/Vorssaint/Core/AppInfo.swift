// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Static identity of the app, shared by UI, notifications and tooling.
enum AppInfo {
    static let name = "ZelaMac"
    static let copyright = "ZelaMac · GPL-3.0 · baseado no / based on Vorssaint (© 2026 Vorssaint)"
    static let upstreamName = "Vorssaint"
    static let upstreamURL = URL(string: "https://github.com/vorssaint/vorssaint-utils")!

    /// "owner/name" on GitHub, stamped by build.sh from `zelamac.conf`. Nil until
    /// the project is published: with no repository the app asks nobody for
    /// updates, so it can never follow an address that belongs to someone else.
    static let repository: String? = {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "ZelaRepository") as? String,
              value.range(of: #"^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$"#, options: .regularExpression) != nil
        else { return nil }
        return value
    }()
    static var repositoryURL: URL {
        repository.flatMap { URL(string: "https://github.com/\($0)") } ?? upstreamURL
    }
    static var releasesURL: URL? { repository.flatMap { URL(string: "https://github.com/\($0)/releases/latest") } }
    static var issuesURL: URL? { repository.flatMap { URL(string: "https://github.com/\($0)/issues/new") } }

    /// Installing an update in place and driving the fans both trust an Apple
    /// Developer ID signature. Builds without one open the download page and
    /// leave the fans to macOS.
    static var hasDeveloperID: Bool { !teamID.hasPrefix("ZELAMAC") }
    static let teamID = "ZELAMAC000"
    /// Temporary public links need a server this project does not run.
    static let linkSharingAvailable = false
    /// The donation page stays out until the project has one of its own.
    static let donationsAvailable = false

    /// The bundle version. The fallback only applies to the bare binary
    /// (e.g. `--selftest`), never the shipped app, which reads its Info.plist.
    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    /// True for the local "Vorssaint (Developer)" build (bundle id ends in `.dev`).
    /// It is never published and never auto-updates; all work is tested here first.
    static var isDeveloperBuild: Bool {
        (Bundle.main.bundleIdentifier ?? "").hasSuffix(".dev")
    }

    /// True when the current version is a pre-release (e.g. 3.3.4-beta.1 or 3.3.4-rc.1).
    static var isBeta: Bool {
        if isDeveloperBuild && UserDefaults.standard.bool(forKey: DefaultsKey.simulateBetaUI) {
            return true
        }
        let v = version.lowercased()
        return v.contains("-beta") || v.contains("-rc") || v.contains("-alpha")
    }

    /// The git commit a Developer build was compiled from, e.g. "ed2ebba · 2026-06-15 21:30"
    /// (or with a "-dirty" suffix on the SHA for uncommitted changes). build.sh stamps
    /// this into the Developer bundle only, so you can confirm at a glance that the
    /// running dev app matches the source you are about to change. nil in the official app.
    static var buildCommit: String? {
        Bundle.main.object(forInfoDictionaryKey: "VorssaintBuildCommit") as? String
    }
}
