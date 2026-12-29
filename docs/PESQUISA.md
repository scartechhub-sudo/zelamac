# Pesquisa

Feita em 28/12/2026, só com fontes públicas: sites oficiais, manuais, notas de versão e a API do GitHub. Nenhum app pago foi descompilado. Alguns proíbem isso em contrato, e o Vorssaint tem código aberto, então foi lido direto.

## Por que o Vorssaint impedia a tela cheia

O recurso "botão verde maximiza" intercepta o clique e só estica a janela até a barra de menus e o Dock (`Services/WindowMaximizer.swift`). Ele nasce desligado, mas o conjunto "Janelas" e a primeira instalação do recurso o ligam. No ZelaMac, nenhum conjunto o liga.

## Os 10 apps comparados

| App | Preço visto | Forte | O que aprendemos |
|---|---|---|---|
| [Vorssaint](https://github.com/vorssaint/vorssaint-utils) | Grátis, GPL | 81 recursos num app só | É a base do ZelaMac |
| [CleanMyMac](https://macpaw.com/cleanmymac) | R$ 199,90/ano na App Store | Limpeza guiada | Faltam histórico e desfazer claros |
| [DaisyDisk](https://daisydiskapp.com) | US$ 9,99 | Mapa do disco | Apaga de vez; preferimos a Lixeira |
| [OnyX](https://www.titanium-software.fr/en/onyx.html) | Grátis | Manutenção | Difícil para quem não é técnico |
| [Hazel](https://www.noodlesoft.com) | US$ 42 | Regras automáticas de arquivos | Regras prontas em vez de um editor |
| [iStat Menus](https://bjango.com/mac/istatmenus/) | US$ 11,99 | Monitoramento detalhado | Mostrar números não explica a causa |
| [TG Pro](https://www.tunabellysoftware.com/tgpro/) | US$ 10, em promoção | Temperatura e ventoinha | Sem ventoinha, só dá para monitorar |
| [Sensei](https://cindori.com/sensei) | US$ 29/ano | Monitor e limpeza juntos | Animação pode pesar mais que o ganho |
| [BetterTouchTool](https://folivora.ai) | US$ 15 | Gestos e janelas | Poder demais confunde |
| [Raycast](https://www.raycast.com/pricing) | Grátis; Pro US$ 10/mês | Lançador e IA | Usar a IA da própria pessoa, sem cobrar |

O [Bartender](https://macbartender.com) também foi avaliado. Organizar ícones da barra ficou para depois: mudanças recentes do macOS quebraram apps desse tipo. Preços mudam; confira nos sites.

## 50 repositórios

Seleção feita por estrelas em buscas por tema (barra de menus, limpeza, monitor, janelas e skills de agentes), sem os que não têm relação. A busca do GitHub não garante que nenhum tenha escapado.

### 35 apps de Mac

| Repositório | Estrelas | Licença | O que faz |
|---|---:|---|---|
| [exelban/stats](https://github.com/exelban/stats) | 44.304 | MIT | macOS system monitor in your menu bar |
| [vorssaint/vorssaint-utils](https://github.com/vorssaint/vorssaint-utils) | 40.385 | GPL-3.0 | Free and open-source macOS menu bar toolkit. |
| [MonitorControl/MonitorControl](https://github.com/MonitorControl/MonitorControl) | 35.111 | MIT | 🖥 Control your display's brightness & volume on your Mac as if it was a native Apple Display. Use Apple… |
| [jordanbaird/Ice](https://github.com/jordanbaird/Ice) | 30.297 | GPL-3.0 | Powerful menu bar manager for macOS |
| [asmvik/yabai](https://github.com/asmvik/yabai) | 29.930 | MIT | A tiling window manager for macOS based on binary space partitioning |
| [nikitabobko/AeroSpace](https://github.com/nikitabobko/AeroSpace) | 24.224 | MIT | AeroSpace is an i3-like tiling window manager for macOS |
| [matryer/xbar](https://github.com/matryer/xbar) | 18.088 | MIT | Put the output from any script or program into your macOS Menu Bar (the BitBar reboot) |
| [ianyh/Amethyst](https://github.com/ianyh/Amethyst) | 16.373 | MIT | Automatic tiling window manager for macOS à la xmonad. |
| [consolelabs/hidden](https://github.com/consolelabs/hidden) | 15.999 | MIT | An ultra-light MacOS utility that helps hide menu bar icons |
| [ronitsingh10/FineTune](https://github.com/ronitsingh10/FineTune) | 10.609 | GPL-3.0 | FineTune, a macOS menu bar app for per-app volume control, multi-device output, audio routing, and 10-band… |
| [darrylmorley/whatcable](https://github.com/darrylmorley/whatcable) | 9.591 | NOASSERTION | macOS menu bar app that tells you, in plain English, what each USB-C cable plugged into your Mac can… |
| [momenbasel/PureMac](https://github.com/momenbasel/PureMac) | 8.981 | MIT | Free, open-source macOS cleaner. CleanMyMac alternative with zero telemetry. Native SwiftUI, scheduled… |
| [Mortennn/Dozer](https://github.com/Mortennn/Dozer) | 8.715 | MPL-2.0 | Hide menu bar icons on macOS |
| [harry0703/MangoDisk](https://github.com/harry0703/MangoDisk) | 7.899 | GPL-3.0 | Safety-first disk cleaner and space analyzer for macOS, Windows and Linux, with duplicate cleanup, app… |
| [newmarcel/KeepingYouAwake](https://github.com/newmarcel/KeepingYouAwake) | 7.147 | MIT | Prevents your Mac from going to sleep. |
| [Tencent/lemon-cleaner](https://github.com/Tencent/lemon-cleaner) | 6.397 | NOASSERTION | 腾讯柠檬清理是针对macOS系统专属制定的清理工具。主要功能包括重复文件和相似照片的识别、软件的定制化垃圾扫描、可视化的全盘空间分析、内存释放、浏览器隐私清理以及设备实时状态的监控等。重点聚焦清理功能，对上百款软件… |
| [jacklandrin/OnlySwitch](https://github.com/jacklandrin/OnlySwitch) | 6.134 | MIT | 👑 The all-in-one macOS menu bar companion: customizable controls, system monitor, AI Agent, Shortcuts,… |
| [swiftbar/SwiftBar](https://github.com/swiftbar/SwiftBar) | 4.921 | MIT | Powerful macOS menu bar customization tool |
| [AdventDevInc/kudu](https://github.com/AdventDevInc/kudu) | 4.770 | MIT | Free Windows, Mac and Linux cleaner, scanner, and more. |
| [hamed-elfayome/Claude-Usage-Tracker](https://github.com/hamed-elfayome/Claude-Usage-Tracker) | 3.925 | MIT | Native macOS menu bar app for tracking Claude AI usage limits in real-time. Built with Swift/SwiftUI. |
| [macmade/Hot](https://github.com/macmade/Hot) | 3.079 | MIT | Hot is macOS menu bar application that displays the CPU speed limit due to thermal issues. |
| [didriksg/Crisp](https://github.com/didriksg/Crisp) | 2.848 | MIT | Every display control macOS hides, in one menu bar app: sharp HiDPI/Retina scaling (no more blurry or tiny… |
| [Jarvis322/macos-sysdata](https://github.com/Jarvis322/macos-sysdata) | 2.625 | NOASSERTION | See what is really inside macOS System Data and delete it item by item. A free menu bar app that explains… |
| [iglance/iGlance](https://github.com/iglance/iGlance) | 2.487 | GPL-3.0 | Free system monitor for OSX and macOS. See all system information at a glance in the menu bar. |
| [iliyami/MacSai](https://github.com/iliyami/MacSai) | 2.339 | BSD-3-Clause | Mac Sai: the open-source Mac cleaner, optimizer, and malware scanner. A free, Apple-notarized alternative… |
| [jithin-sabu/purge-app](https://github.com/jithin-sabu/purge-app) | 2.299 | MIT | Free up your Mac. Safely. A free, open-source native Mac app that clears the cache and junk your Mac piles… |
| [guhcostan/mac-cleaner-cli](https://github.com/guhcostan/mac-cleaner-cli) | 2.070 | MIT | Free macOS CLI to clean disk space — caches, logs, Homebrew, Xcode. Open-source alternative to CleanMyMac |
| [caezium/burrow](https://github.com/caezium/burrow) | 1.900 | MIT | 🐹 Cleanup, app management, maintenance, disk analysis, and live status in one free, open-source, native… |
| [mactools-app/MacTools](https://github.com/mactools-app/MacTools) | 1.474 | GPL-3.0 | A free and open-source collection of native macOS menu bar tools. |
| [DanielStormApps/Fanny](https://github.com/DanielStormApps/Fanny) | 1.407 | MIT | Monitor your Mac's fan speed and CPU/GPU temperature from your Menu Bar and Widget. |
| [Zesty0wl/mac-performance-monitor](https://github.com/Zesty0wl/mac-performance-monitor) | 1.078 | MIT | A diagnostic performance logging utility for macOS: logs CPU, memory, GPU, network, and battery from the… |
| [kennss/SiliconScope](https://github.com/kennss/SiliconScope) | 1.069 | MIT | Sudoless Apple Silicon system monitor (native SwiftUI GUI) with ANE / Media Engine / memory-bandwidth tracking |
| [TuguiDragos/Peel](https://github.com/TuguiDragos/Peel) | 899 | GPL-3.0 | A Mac uninstaller that shows its work |
| [gostonx/uninstally](https://github.com/gostonx/uninstally) | 773 | MIT | A clean, native macOS uninstaller. Completely removes apps and every file they leave behind using smart… |
| [jasonwong1991/WonderBox](https://github.com/jasonwong1991/WonderBox) | 606 | MIT | A native macOS system toolkit: honest memory optimization, deep cleanup that finds the real space hogs,… |

### 15 skills e agentes

| Repositório | Estrelas | Licença | O que faz |
|---|---:|---|---|
| [morluto/rea](https://github.com/morluto/rea) | 513.815 | MIT | Reverse engineer anything, Reimagine everything. RE anything from app behavior down to native binaries.  … |
| [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) | 221.031 | MIT | Makes your AI agent think like the laziest senior dev in the room. The best code is the code you never wrote. |
| [anthropics/skills](https://github.com/anthropics/skills) | 213.074 | ? | Public repository for Agent Skills |
| [garrytan/gstack](https://github.com/garrytan/gstack) | 146.188 | MIT | Ship agent-written code you can trust: review, QA, a destructive-command guard and PRs that carry their… |
| [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) | 134.528 | MIT | Agent skills that give coding agents taste: art direction, reference images and a browser check instead of… |
| [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | 132.093 | Apache-2.0 | The design vocabulary for your coding agent. Steer with polish and bolder, review with critique and audit,… |
| [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) | 127.151 | MIT | Production-grade engineering skills for AI coding agents. |
| [KnowifyLab/Understand-Anything](https://github.com/KnowifyLab/Understand-Anything) | 98.064 | MIT | Graphs that teach > graphs that impress. Turn any code into an interactive knowledge graph you can… |
| [blader/humanizer](https://github.com/blader/humanizer) | 85.323 | MIT | Agent skill that removes signs of AI-generated writing from text |
| [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) | 69.008 | MIT | Marketing skills for Claude Code and AI agents. CRO, copywriting, SEO, analytics, and growth engineering. |
| [emilkowalski/skills](https://github.com/emilkowalski/skills) | 68.938 | MIT | Skills for Designers and Engineers. |
| [alibaba/open-code-review](https://github.com/alibaba/open-code-review) | 62.211 | Apache-2.0 | Secure, fast, efficient, battle-tested at Alibaba's scale. Hybrid architecture code review tool:… |
| [wshobson/agents](https://github.com/wshobson/agents) | 44.209 | MIT | Marketplace of plugins, agents, skills, and commands for Claude Code, Codex, Cursor, OpenCode,… |
| [VoltAgent/claude-code-skills](https://github.com/VoltAgent/claude-code-skills) | 38.666 | MIT | Claude Code skills: a curated collection of 1000+ agent skills from official dev teams and the community,… |
| [rshankras/claude-code-apple-skills](https://github.com/rshankras/claude-code-apple-skills) | 972 | MIT | Claude Code skills for Apple platform development (iOS, macOS, iPadOS) — product validation, code… |

## Sobre "reverse engineer anything"

O [tópico](https://github.com/topics/reverse-engineer-anything) reúne sobretudo listas, kits e estudos de caso. O principal projeto é o [morluto/rea](https://github.com/morluto/rea), que liga um agente a ferramentas como Ghidra. Aproveitamos o método, não a descompilação: uma pergunta por vez, evidência com arquivo e linha, e "não sei" quando falta prova.

## ArtCraft

Eles publicam cada app no GitHub, com download pelo site. O ritmo real não é semanal: varia de dias a meses. Copiamos o botão único de download, os códigos SHA-256 e as notas curtas.
