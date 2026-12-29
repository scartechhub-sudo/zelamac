// SPDX-License-Identifier: GPL-3.0-or-later

import SwiftUI

/// Holds the assistant's state between openings of the panel.
final class AssistantModel: ObservableObject {
    static let shared = AssistantModel()

    @Published private(set) var snapshot: AssistantSnapshot?
    @Published private(set) var answer: AssistantAnswer?
    @Published private(set) var answered = Date.distantPast
    private var answeredWarnings: [Bool] = []
    private static let answerLife: TimeInterval = 30 * 60
    @Published private(set) var failure: AssistantClient.Failure?
    @Published private(set) var isAsking = false
    @Published private(set) var space: [SpaceItem]?
    @Published private(set) var isMeasuring = false
    @Published private(set) var hasClaude = false
    @Published var question = ""
    private var client: AssistantClient?

    func refresh(then next: ((AssistantSnapshot) -> Void)? = nil) {
        let (system, tidy, space) = (SystemMonitor.shared.snapshot, DownloadsTidyService.shared.findings, space)
        DispatchQueue.global(qos: .userInitiated).async {
            let fresh = AssistantSnapshot.collect(system: system, tidy: tidy, space: space)
            let found = AssistantClient.executable != nil
            DispatchQueue.main.async {
                self.snapshot = fresh
                // An old answer must not stand over a new problem.
                if self.answer != nil, Date().timeIntervalSince(self.answered) > Self.answerLife
                    || fresh.warnings != self.answeredWarnings { self.answer = nil }
                self.hasClaude = found
                next?(fresh)
            }
        }
    }

    func ask() {
        guard !isAsking else { return }
        isAsking = true
        failure = nil
        let client = AssistantClient()
        self.client = client
        refresh { [weak self] snapshot in
            guard let self else { return }
            client.ask(snapshot, question: self.question,
                       language: AssistantStrings.current.promptLanguage) { result in
                guard self.client === client else { return }
                self.isAsking = false
                self.client = nil
                switch result {
                case .success(let answer):
                    self.answer = answer
                    self.answered = Date()
                    self.answeredWarnings = snapshot.warnings
                case .failure(.cancelled): break
                case .failure(let failure): self.failure = failure
                }
            }
        }
    }

    func cancel() {
        client?.cancel()
        client = nil
        isAsking = false
    }

    func stopNow() { client?.stopNow() }

    func measureSpace() {
        guard !isMeasuring else { return }
        isMeasuring = true
        DispatchQueue.global(qos: .utility).async {
            let items = SpaceFinder.measure()
            DispatchQueue.main.async {
                self.space = items
                self.isMeasuring = false
                self.refresh()
            }
        }
    }
}

struct AssistantSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var model = AssistantModel.shared
    @ObservedObject private var tidy = DownloadsTidyService.shared
    @Environment(\.openURL) private var openURL
    @State private var showsSent = false
    @State private var openRule: TidyRule?
    var collapsible = true

    private var s: AssistantStrings { .current }

    var body: some View {
        PanelSection(.assistant, title: s.title, collapsible: collapsible) {
            VStack(alignment: .leading, spacing: 10) {
                diagnosis.panelCard()
                downloads.panelCard()
                space.panelCard()
            }
            .font(.system(size: 11.5))
            .onAppear { model.refresh() }
        }
    }

    // MARK: Diagnosis

    private var diagnosis: some View {
        VStack(alignment: .leading, spacing: 9) {
            if let answer = model.answer {
                Text(answer.resumo).font(.system(size: 12.5, weight: .medium)).textSelection(.enabled)
                ForEach(Array(answer.achados.enumerated()), id: \.offset) { finding($1) }
                note(String(format: s.answeredAt, model.answered.formatted(date: .omitted, time: .shortened)))
            } else if let snapshot = model.snapshot {
                let findings = snapshot.localFindings(s)
                if findings.isEmpty {
                    Label(s.allGood, systemImage: "checkmark.circle.fill").font(.system(size: 12.5, weight: .medium))
                }
                ForEach(Array(findings.enumerated()), id: \.offset) { finding($1) }
                note(s.basedOnRules)
            } else {
                ProgressView().controlSize(.small)
            }
            Divider()
            if model.hasClaude { askControls } else if model.snapshot != nil {
                note(s.notInstalled)
                Button(s.howToInstall) { openURL(URL(string: "https://code.claude.com/docs/en/setup")!) }
                    .controlSize(.small)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var askControls: some View {
        TextField(s.askPlaceholder, text: $model.question)
            .textFieldStyle(.roundedBorder)
            .onSubmit { model.ask() }
        HStack {
            if model.isAsking {
                ProgressView().controlSize(.small)
                note(s.analyzing)
                Spacer()
                Button(s.cancel) { model.cancel() }.controlSize(.small)
            } else {
                Button { model.ask() } label: { Label(s.analyze, systemImage: "sparkles") }
                    .buttonStyle(.borderedProminent)
                Spacer()
            }
        }
        if let failure = model.failure { Text(message(failure)).foregroundStyle(.orange) }
        DisclosureGroup(s.sendsTitle, isExpanded: $showsSent) {
            VStack(alignment: .leading, spacing: 6) {
                note(s.sendsNote)
                Text(model.snapshot?.json ?? "")
                    .font(.system(size: 9.5, design: .monospaced))
                    .textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(.secondary)
    }

    private func finding(_ item: AssistantFinding) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.titulo).font(.system(size: 12, weight: .semibold))
            Text(item.explicacao).foregroundStyle(.secondary)
            if let title = title(item.acao) {
                Button(title) { perform(item.acao) }.controlSize(.small)
            }
        }
    }

    private func title(_ action: AssistantAction) -> String? {
        switch action {
        case .tidy_downloads: return s.actionTidy
        case .open_cleaner: return s.actionCleaner
        case .show_space: return s.actionSpace
        case .open_activity: return s.actionActivity
        case .open_trash: return s.actionTrash
        case .none: return nil
        }
    }

    private func perform(_ action: AssistantAction) {
        switch action {
        case .tidy_downloads: tidy.scan()
        case .open_cleaner:
            SettingsRouter.shared.request(FeatureSettingsDestination(.cleaner))
            appDelegate()?.openSettingsWindow()
        case .show_space: model.measureSpace()
        case .open_activity:
            NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/Utilities/Activity Monitor.app"))
        case .open_trash:
            NSWorkspace.shared.open(FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".Trash"))
        case .none: break
        }
    }

    private func message(_ failure: AssistantClient.Failure) -> String {
        switch failure {
        case .missing: return s.notInstalled
        case .needsSignIn: return s.needsSignIn
        case .limit: return s.limitReached
        case .outdated: return s.outdated
        case .failed, .cancelled: return s.failed
        }
    }

    // MARK: Downloads

    private var downloads: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(s.tidyTitle, systemImage: "tray.and.arrow.down.fill").font(.system(size: 12, weight: .semibold))
                Spacer()
                if tidy.isWorking { ProgressView().controlSize(.mini) }
            }
            if tidy.enabled {
                Label(s.tidyOn, systemImage: "checkmark.circle.fill").foregroundStyle(.green)
            } else { note(s.tidyIntro) }
            if tidy.logFailed { Text(s.tidyLogFailed).foregroundStyle(.orange) }
            if tidy.cannotRead { Text(s.tidyNoAccess).foregroundStyle(.orange) }
            if let findings = tidy.findings {
                if findings.isEmpty { note(s.tidyNothing) }
                ForEach(TidyRule.allCases) { rule in
                    row(rule, findings.filter { $0.rule == rule })
                }
            }
            HStack {
                if tidy.findings == nil {
                    Button(s.tidyPreview) { tidy.scan() }.buttonStyle(.borderedProminent)
                } else if !tidy.enabled {
                    Button(s.tidyActivate) { tidy.activate() }
                        .buttonStyle(.borderedProminent)
                        .disabled(tidy.settings.automatic.isEmpty)
                } else {
                    Button(s.runNow) { tidy.runNow() }
                }
                if tidy.enabled { Button(s.tidyPause) { tidy.enabled = false } }
            }
            .controlSize(.small)
            .disabled(tidy.isWorking)
            history
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private func row(_ rule: TidyRule, _ files: [TidyFinding]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                // Installers are only ever suggested, never removed by themselves.
                if rule != .oldInstaller {
                    Toggle(name(rule), isOn: Binding(
                        get: { tidy.settings.automatic.contains(rule) },
                        set: { on in
                            if on { tidy.settings.automatic.insert(rule) } else { tidy.settings.automatic.remove(rule) }
                        }))
                        .toggleStyle(.checkbox)
                        .help(s.automatic)
                } else { Text(name(rule)) }
                if rule == .oldPDF {
                    Picker("", selection: $tidy.settings.pdfAgeDays) {
                        ForEach(TidySettings.pdfAgeChoices, id: \.self) { Text($0 == 1 ? s.oneDay : String(format: s.days, $0)).tag($0) }
                    }
                    .labelsHidden().controlSize(.mini).fixedSize()
                    .onChange(of: tidy.settings.pdfAgeDays) { _, _ in tidy.scan() }
                }
                Spacer(minLength: 0)
            }
            if !files.isEmpty {
                HStack(spacing: 8) {
                    Text("\(files.count) · \(DownloadsTidyService.size(files.reduce(0) { $0 + $1.size }))")
                        .foregroundStyle(.secondary)
                    Button(s.seeFiles) { openRule = openRule == rule ? nil : rule }.buttonStyle(.link)
                    Spacer(minLength: 0)
                }
                if openRule == rule {
                    ForEach(files.prefix(12)) { file in
                        Text(file.url.lastPathComponent).lineLimit(1).truncationMode(.middle)
                            .font(.system(size: 10.5)).foregroundStyle(.secondary)
                            .help(file.url.lastPathComponent)
                    }
                    if files.count > 12 { note("+\(files.count - 12)") }
                    Button(s.moveToTrash) { tidy.trash(rule) }.controlSize(.small).disabled(tidy.isWorking)
                }
            }
        }
    }

    @ViewBuilder private var history: some View {
        let batch = tidy.lastBatch
        if !batch.isEmpty {
            Divider()
            HStack {
                Text(String(format: s.moved, batch.count, DownloadsTidyService.size(batch.reduce(0) { $0 + $1.size })))
                Spacer()
                Button(s.undoAll) { tidy.restore(batch) }.controlSize(.small).disabled(tidy.isWorking)
            }
            note(s.movedNote)
            DisclosureGroup(s.recent) {
                LazyVStack(spacing: 4) {
                    ForEach(tidy.records.filter { !$0.restored }) { record in
                        let name = URL(fileURLWithPath: record.originalPath).lastPathComponent
                        HStack {
                            Text(name).lineLimit(1).truncationMode(.middle).help(name)
                            Spacer(minLength: 4)
                            Button(s.undo) { tidy.restore([record]) }.buttonStyle(.link).disabled(tidy.isWorking)
                        }
                        .font(.system(size: 10.5))
                    }
                }
            }
            .foregroundStyle(.secondary)
        }
        if tidy.undoFailed { Text(s.undoFailed).foregroundStyle(.orange) }
    }

    private func name(_ rule: TidyRule) -> String {
        switch rule {
        case .duplicate: return s.ruleDuplicate
        case .officeLock: return s.ruleLock
        case .oldPDF: return s.rulePDF
        case .oldInstaller: return s.ruleInstaller
        }
    }

    // MARK: Space

    private var space: some View {
        VStack(alignment: .leading, spacing: 7) {
            Label(s.spaceTitle, systemImage: "internaldrive.fill").font(.system(size: 12, weight: .semibold))
            note(s.spaceIntro)
            if let items = model.space {
                if items.isEmpty { note(s.spaceEmpty) }
                ForEach(items) { item in
                    HStack {
                        Text(item.name).lineLimit(1)
                        Spacer(minLength: 4)
                        Text(DownloadsTidyService.size(item.bytes)).monospacedDigit().foregroundStyle(.secondary)
                        Button { NSWorkspace.shared.activateFileViewerSelecting([item.url]) } label: {
                            Image(systemName: "folder")
                        }
                        .buttonStyle(.borderless).help(s.showInFinder).accessibilityLabel(s.showInFinder)
                    }
                }
            }
            Button(model.isMeasuring ? s.spaceMeasuring : s.spaceMeasure) { model.measureSpace() }
                .controlSize(.small).disabled(model.isMeasuring)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func note(_ text: String) -> some View {
        Text(text).font(.system(size: 10.5)).foregroundStyle(.secondary)
    }
}
