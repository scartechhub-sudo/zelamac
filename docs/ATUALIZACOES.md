# Como saem as versões

- **Segunda-feira:** `sincronizar.yml` busca a última versão estável do Vorssaint, troca a identidade, junta ao ZelaMac e abre um pull request com uma nova versão no `Info.plist` e no `CHANGELOG.md`. Se houver conflito, abre uma issue.
- **Até quarta:** uma pessoa revê, testa e aceita. Mudanças próprias seguem o mesmo caminho: aumente a versão e descreva em `CHANGELOG.md`, em frases curtas.
- **Quinta-feira:** `lancar.yml` compila, testa e publica a versão que estiver em `main`. Se ela já foi publicada, não faz nada.

Nada entra em `main` sem revisão. Semana sem novidade útil não tem versão.

## Teste manual antes de aceitar

1. Botão verde do Safari: a barra de menus e o Dock somem.
2. Aba IA: o diagnóstico aparece sem internet; "Analisar" mostra o que envia.
3. Downloads com duas cópias do mesmo arquivo: uma vai para a Lixeira e volta com Desfazer.

## Preparar o repositório uma vez

1. Escreva `repository=dono/nome` em `zelamac.conf`.
2. Rode `Tools/first-history.sh` uma vez. Ele cria os branches `main` e `upstream-rebranded` com a origem comum que a sincronização precisa. Envie os dois para o GitHub.
3. Em Settings › Actions › General, permita que o GitHub Actions crie pull requests.
4. Rode `python3 Tools/build-site.py` e publique `dist/site`.
