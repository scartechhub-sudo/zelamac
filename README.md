# ZelaMac

**A IA que cuida do seu Mac.** Mostra o que está ocupando espaço, pesando ou esquentando, explica em português e só limpa de um jeito que dá para desfazer. Grátis e de código aberto.

ZelaMac is a free, open source menu bar app that explains how your Mac is doing and tidies Downloads with undo. The app also speaks English and more than a dozen other languages.

> Versão independente e modificada do [Vorssaint](https://github.com/vorssaint/vorssaint-utils) 3.4.7 (commit `21781ee`), alterada a partir de 28/12/2026. Não tem vínculo com Vorssaint, Anthropic ou Apple.

## O que muda em relação ao Vorssaint

- **Tela cheia de verdade.** O botão verde usa a tela cheia do macOS. Maximizar sem tela cheia continua disponível, como opção desligada.
- **Aba IA.** Um diagnóstico feito no próprio Mac, sem internet. Se você usa o Claude Code, ele pode explicar os números e responder perguntas. O app mostra quais dados vão. A IA não apaga arquivos nem executa comandos.
- **Limpeza dos Downloads com desfazer.** Depois que você liga, uma vez por dia o app move para a Lixeira cópias idênticas e restos do Office. PDFs antigos são opcionais, de 1 a 60 dias.
- **O que ocupa espaço.** Mede pastas grandes que crescem sem você ver, como caches e modelos de IA.

O resto vem do Vorssaint: volume por app, monitor do sistema, janelas lado a lado, histórico da área de transferência, desinstalador, capturas e mais. Você instala só o que usar.

## Instalar

Precisa de um Mac com chip Apple (M1 em diante) e macOS 14 ou mais novo.

1. [Baixe o ZelaMac](https://github.com/scartechhub-sudo/zelamac/releases/latest/download/ZelaMac.dmg) (ou veja o [site](https://zelamac.samuel-f-batista.workers.dev)) e arraste o ZelaMac para Aplicativos.
2. Abra. O macOS vai bloquear, porque o app ainda não tem a assinatura paga da Apple. Feche o aviso.
3. Em **Ajustes do Sistema › Privacidade e Segurança**, clique em **Abrir Mesmo Assim** ([explicação da Apple](https://support.apple.com/pt-br/102445)).

Não deixe o Vorssaint e o ZelaMac abertos ao mesmo tempo: os dois controlam os mesmos atalhos.

## O que ainda não funciona

- Controle de ventoinha e atualização instalada pelo próprio app dependem de uma assinatura Apple Developer ID. Por enquanto, o app avisa e abre a página de download.
- Sem essa assinatura, o macOS pode pedir de novo as permissões de Acessibilidade e Gravação de Tela a cada versão.
- A IA precisa do Claude Code instalado e de uma conta paga da Anthropic. É opcional.

## Compilar

```sh
./build.sh
./build/ZelaMac --selftest
./build.sh --test
./Tools/make-dmg.sh
```

Basta ter as Command Line Tools do Xcode. O código próprio do ZelaMac fica em `Sources/Vorssaint/Fork/`; o resto muda o mínimo possível para receber as novidades do Vorssaint. Veja [como as versões semanais funcionam](docs/ATUALIZACOES.md).

## Licença e créditos

[GPL 3.0 ou posterior](LICENSE). O código original é © 2026 Vorssaint e colaboradores; obrigado a todos. Nome e ícone: veja [TRADEMARKS.md](TRADEMARKS.md). Mac é marca da Apple Inc. Claude é marca da Anthropic.
