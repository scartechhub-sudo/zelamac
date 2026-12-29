// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation

/// Words of the AI tab. Portuguese and English are written by hand; the other
/// languages read the English ones until someone translates them.
struct AssistantStrings {
    let title, panelDescription: String
    let analyze, analyzing, cancel, askPlaceholder, sendsTitle, sendsNote: String
    let notInstalled, howToInstall, needsSignIn, limitReached, failed, outdated, basedOnRules, answeredAt: String
    let allGood, diskLow, diskLowWhy, memoryTight, memoryTightWhy, hot, hotWhy, longUptime, longUptimeWhy: String
    let tidyTitle, tidyIntro, tidyPreview, tidyNothing, tidyActivate, tidyPause, tidyOn, tidyNoAccess, tidyLogFailed: String
    let ruleDuplicate, ruleLock, rulePDF, ruleInstaller, automatic, oneDay, days, moveToTrash, moved, movedNote: String
    let undo, undoAll, undoFailed, recent, seeFiles, runNow: String
    let spaceTitle, spaceIntro, spaceMeasure, spaceMeasuring, showInFinder, spaceEmpty: String
    let actionTidy, actionCleaner, actionSpace, actionActivity, actionTrash: String
    let updatesUnavailable, feedbackUnavailable, fanUnavailable, unofficial: String
    let promptLanguage: String

    static var current: AssistantStrings {
        L10n.shared.language == .ptBR ? portuguese : english
    }

    static let portuguese = AssistantStrings(
        title: "IA", panelDescription: "Explica o que está pesando no Mac e cuida dos Downloads.",
        analyze: "Analisar meu Mac", analyzing: "Analisando… Pode continuar usando o Mac.", cancel: "Cancelar",
        askPlaceholder: "Pergunte algo (opcional)", sendsTitle: "O que é enviado",
        sendsNote: "Vão para o Claude, pela sua própria conta, só a pergunta e estes números, medidos de novo quando você clica em Analisar. Nomes e conteúdo de arquivos não vão.",
        notInstalled: "Para ter as explicações da IA, instale o Claude Code e entre na sua conta (plano pago ou API). Sem ele, o resto continua funcionando.",
        howToInstall: "Ver como instalar",
        needsSignIn: "Falta entrar na sua conta do Claude. Abra o Terminal, digite claude e siga a tela.",
        limitReached: "O limite de uso da sua conta do Claude foi atingido. Tente mais tarde.",
        failed: "Não consegui analisar agora. Nada foi alterado.",
        outdated: "Seu Claude Code está desatualizado. No Terminal, rode: claude update",
        basedOnRules: "Medido neste Mac", answeredAt: "Resposta do Claude às %@",
        allGood: "Tudo certo por aqui. Nada para fazer.",
        diskLow: "Disco quase cheio: restam %@", diskLowWhy: "Com pouco espaço, o macOS fica sem folga para a memória virtual e tudo trava mais.",
        memoryTight: "Memória no limite", memoryTightWhy: "O Mac está usando o disco como memória (%@). Feche o que não precisa: %@.",
        hot: "O Mac está quente", hotWhy: "O macOS pode reduzir a velocidade para esfriar. Veja qual app está puxando o processador.",
        longUptime: "Ligado há %d dias", longUptimeWhy: "Reiniciar de vez em quando libera a memória que ficou presa.",
        tidyTitle: "Downloads sempre em ordem",
        tidyIntro: "Uma vez por dia, movo para a Lixeira só o que você marcar. Dá para desfazer.",
        tidyPreview: "Ver o que pode sair", tidyNothing: "Nada para tirar dos Downloads.",
        tidyActivate: "Ativar limpeza diária", tidyPause: "Pausar", tidyOn: "Limpeza diária ligada",
        tidyNoAccess: "Não consegui ler a pasta Downloads. Libere em Ajustes do Sistema > Privacidade e Segurança > Arquivos e Pastas.",
        tidyLogFailed: "Não consegui ler ou gravar o registro que permite desfazer. Por segurança, parei de mover arquivos. Veja se há espaço no disco e ative de novo.",
        ruleDuplicate: "Cópias repetidas (uma sempre fica)", ruleLock: "Restos do Word e do Excel (~$)",
        rulePDF: "PDFs parados há", ruleInstaller: "Instaladores antigos (.dmg, .pkg)",
        automatic: "Automático", oneDay: "1 dia", days: "%d dias", moveToTrash: "Mover para a Lixeira",
        moved: "%d na Lixeira (%@)", movedNote: "O espaço só é liberado quando você esvaziar a Lixeira.",
        undo: "Devolver", undoAll: "Desfazer", undoFailed: "Não deu para devolver: o arquivo saiu da Lixeira ou já existe outro com o mesmo nome.",
        recent: "Movidos há pouco", seeFiles: "Ver arquivos", runNow: "Limpar agora",
        spaceTitle: "O que ocupa espaço", spaceIntro: "Pastas que costumam crescer sem você ver. Aqui só medimos; nada é apagado.",
        spaceMeasure: "Medir", spaceMeasuring: "Medindo…", showInFinder: "Mostrar no Finder", spaceEmpty: "Nenhuma pasta grande encontrada.",
        actionTidy: "Ver Downloads", actionCleaner: "Abrir Limpeza", actionSpace: "Ver o que ocupa espaço",
        actionActivity: "Abrir Monitor de Atividade", actionTrash: "Abrir Lixeira",
        updatesUnavailable: "As atualizações começam quando o projeto for publicado.",
        feedbackUnavailable: "O canal de sugestões abre quando o projeto for publicado.",
        fanUnavailable: "Controlar a ventoinha exige uma assinatura da Apple que esta versão ainda não tem.",
        unofficial: "Projeto independente, sem vínculo com Apple, Anthropic ou Vorssaint.",
        promptLanguage: "português do Brasil")

    static let english = AssistantStrings(
        title: "AI", panelDescription: "Explains what is weighing on your Mac and keeps Downloads tidy.",
        analyze: "Check my Mac", analyzing: "Checking… You can keep using your Mac.", cancel: "Cancel",
        askPlaceholder: "Ask something (optional)", sendsTitle: "What is sent",
        sendsNote: "Only your question and these numbers go to Claude, through your own account, measured again when you click Check. File names and contents are not sent.",
        notInstalled: "For AI explanations, install Claude Code and sign in to your account (paid plan or API). Everything else works without it.",
        howToInstall: "How to install",
        needsSignIn: "You are not signed in to Claude. Open Terminal, type claude and follow the steps.",
        limitReached: "Your Claude account reached its usage limit. Try again later.",
        failed: "The check did not work this time. Nothing was changed.",
        outdated: "Your Claude Code is out of date. In Terminal, run: claude update",
        basedOnRules: "Measured on this Mac", answeredAt: "Claude's answer at %@",
        allGood: "All good here. Nothing to do.",
        diskLow: "Disk almost full: %@ left", diskLowWhy: "With little space left, macOS has no room for virtual memory and everything stutters.",
        memoryTight: "Memory is at its limit", memoryTightWhy: "The Mac is using the disk as memory (%@). Close what you do not need: %@.",
        hot: "The Mac is running hot", hotWhy: "macOS may slow down to cool off. See which app is pushing the processor.",
        longUptime: "On for %d days", longUptimeWhy: "Restarting now and then frees memory that got stuck.",
        tidyTitle: "Downloads, always tidy",
        tidyIntro: "Once a day, only what you tick moves to the Trash. You can undo it.",
        tidyPreview: "See what can go", tidyNothing: "Nothing to remove from Downloads.",
        tidyActivate: "Turn on daily tidying", tidyPause: "Pause", tidyOn: "Daily tidying is on",
        tidyNoAccess: "The Downloads folder could not be read. Allow it in System Settings > Privacy & Security > Files & Folders.",
        tidyLogFailed: "The record that makes undo possible could not be read or saved, so no more files were moved. Check for free disk space and turn it on again.",
        ruleDuplicate: "Repeated copies (one always stays)", ruleLock: "Word and Excel leftovers (~$)",
        rulePDF: "PDFs untouched for", ruleInstaller: "Old installers (.dmg, .pkg)",
        automatic: "Automatic", oneDay: "1 day", days: "%d days", moveToTrash: "Move to Trash",
        moved: "%d in the Trash (%@)", movedNote: "Space is freed only when you empty the Trash.",
        undo: "Put back", undoAll: "Undo", undoFailed: "It could not be put back: the file left the Trash or another one took its name.",
        recent: "Recently moved", seeFiles: "See files", runNow: "Tidy now",
        spaceTitle: "What takes up space", spaceIntro: "Folders that tend to grow unnoticed. This only measures; nothing is deleted.",
        spaceMeasure: "Measure", spaceMeasuring: "Measuring…", showInFinder: "Show in Finder", spaceEmpty: "No large folder found.",
        actionTidy: "See Downloads", actionCleaner: "Open Cleaner", actionSpace: "See what takes up space",
        actionActivity: "Open Activity Monitor", actionTrash: "Open Trash",
        updatesUnavailable: "Updates start once the project is published.",
        feedbackUnavailable: "Feedback opens once the project is published.",
        fanUnavailable: "Controlling the fans needs an Apple signature this version does not have yet.",
        unofficial: "Independent project, not affiliated with Apple, Anthropic or Vorssaint.",
        promptLanguage: "English")
}
