// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation

/// Everything the assistant may know. It holds numbers, categories and app
/// names, never a file name or a path, and what the screen shows as "sent" is
/// exactly this, encoded.
struct AssistantSnapshot: Codable, Equatable {
    struct App: Codable, Equatable { let app: String; let value: Int }
    struct Folder: Codable, Equatable { let category: String; let gb: Double }

    var macos = ""
    var memory_gb = 0.0
    var memory_pressure = "unknown"
    var swap_used_gb = 0.0
    var disk_total_gb = 0.0
    var disk_free_gb = 0.0
    var cpu_percent: Int?
    var cpu_temperature_c: Int?
    var thermal_state = "nominal"
    var uptime_days = 0
    var top_memory_mb: [App] = []
    var top_cpu_percent: [App] = []
    var downloads_removable: [String: Int]?
    var large_folders: [Folder]?

    var json: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return (try? encoder.encode(self)).map { String(decoding: $0, as: UTF8.self) } ?? "{}"
    }

    var isDiskLow: Bool { disk_total_gb > 0 && (disk_free_gb < 10 || disk_free_gb / disk_total_gb < 0.08) }
    var isMemoryTight: Bool { memory_pressure == "warning" || memory_pressure == "critical" }
    var isHot: Bool { thermal_state == "serious" || thermal_state == "critical" || (cpu_temperature_c ?? 0) >= 95 }

    /// Which local warnings are up, whatever their numbers.
    var warnings: [Bool] { [isDiskLow, isMemoryTight, isHot, uptime_days >= 14] }

    static func gb(_ bytes: some BinaryInteger) -> Double { (Double(bytes) / 1e8).rounded() / 10 }

    /// The system numbers come from the caller, which owns the monitor; the
    /// process lists block, so build this off the main thread.
    static func collect(system: SystemSnapshot, tidy: [TidyFinding]?, space: [SpaceItem]?) -> AssistantSnapshot {
        var result = AssistantSnapshot()
        let version = ProcessInfo.processInfo.operatingSystemVersion
        result.macos = "\(version.majorVersion).\(version.minorVersion)"
        result.memory_gb = Double(ProcessInfo.processInfo.physicalMemory >> 30)
        result.swap_used_gb = gb(SystemInfo.memoryUsage()?.swapUsed ?? system.memorySwapUsed ?? 0)
        switch system.memoryPressure {
        case .normal: result.memory_pressure = "normal"
        case .warning: result.memory_pressure = "warning"
        case .critical: result.memory_pressure = "critical"
        case .unknown: break
        }
        // Space that is really free now, without what macOS might purge later.
        if let volume = try? URL(fileURLWithPath: NSHomeDirectory()).resourceValues(
            forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey]) {
            result.disk_total_gb = gb(volume.volumeTotalCapacity ?? 0)
            result.disk_free_gb = gb(volume.volumeAvailableCapacity ?? 0)
        }
        result.cpu_percent = system.cpuUsage.map { Int(($0 * 100).rounded()) }
        result.cpu_temperature_c = system.cpuTemperature.map { Int($0.rounded()) }
        switch ProcessInfo.processInfo.thermalState {
        case .nominal: result.thermal_state = "nominal"
        case .fair: result.thermal_state = "fair"
        case .serious: result.thermal_state = "serious"
        case .critical: result.thermal_state = "critical"
        @unknown default: break
        }
        result.uptime_days = uptimeDays()
        result.top_memory_mb = ProcessUsageService.shared.top(.memory, limit: 6)
            .map { App(app: $0.name, value: Int($0.value / 1_048_576)) }
        result.top_cpu_percent = ProcessUsageService.shared.top(.cpu, limit: 4)
            .map { App(app: $0.name, value: Int($0.value.rounded())) }
        result.downloads_removable = tidy.map { Dictionary(grouping: $0, by: \.rule.rawValue).mapValues(\.count) }
        result.large_folders = space?.map { Folder(category: $0.id, gb: gb($0.bytes)) }
        return result
    }

    /// Since the last start, sleep included.
    private static func uptimeDays() -> Int {
        var boot = timeval(), size = MemoryLayout<timeval>.stride
        guard sysctlbyname("kern.boottime", &boot, &size, nil, 0) == 0 else { return 0 }
        return max(0, Int(Date().timeIntervalSince1970 - Double(boot.tv_sec)) / 86_400)
    }
}

/// The only things a suggestion can do. The AI answers with one of these names,
/// each opens a screen, and the person still clicks there.
enum AssistantAction: String, Codable, CaseIterable {
    case tidy_downloads, open_cleaner, show_space, open_activity, open_trash, none
}

struct AssistantFinding: Codable, Equatable {
    let titulo: String
    let explicacao: String
    let acao: AssistantAction
}

struct AssistantAnswer: Codable, Equatable {
    let resumo: String
    let achados: [AssistantFinding]
}

extension AssistantSnapshot {
    /// Advice that needs no AI and no connection.
    func localFindings(_ s: AssistantStrings) -> [AssistantFinding] {
        var result: [AssistantFinding] = []
        if isDiskLow {
            result.append(.init(titulo: String(format: s.diskLow, Self.text(disk_free_gb)),
                                explicacao: s.diskLowWhy, acao: .show_space))
        }
        if isMemoryTight {
            result.append(.init(titulo: s.memoryTight, explicacao: String(
                format: s.memoryTightWhy, Self.text(swap_used_gb),
                top_memory_mb.prefix(3).map(\.app).joined(separator: ", ")), acao: .open_activity))
        }
        if isHot { result.append(.init(titulo: s.hot, explicacao: s.hotWhy, acao: .open_activity)) }
        if uptime_days >= 14 {
            result.append(.init(titulo: String(format: s.longUptime, uptime_days),
                                explicacao: s.longUptimeWhy, acao: .none))
        }
        return result
    }

    static func text(_ gb: Double) -> String { String(format: "%.1f GB", locale: .current, gb) }
}
