# Portfólio (Fatec Jacareí, DSM)

Site estático em `docs/` (HTML, CSS e JS puros, publicado pelo GitHub Pages). Conteúdo em `docs/assets/js/content.js`. Não há `package.json` rastreado nem build.

## Ambiente cloud (sessões cloud do Claude Code)

- Ambiente "Padrão" em claude.ai/code, sem variáveis nem segredos (não precisa de `NODE_AUTH_TOKEN`). O preparo roda no hook SessionStart (`.claude/hooks/session-start.sh` → `scripts/cloud-setup.sh`, log em `/tmp/cloud-setup.log`); o setup script do ambiente fica vazio.
- Não há nada para instalar: o script confere `python3`, `node` (checagem de sintaxe do JS) e o Chromium da imagem, e termina com `[cloud-setup] Pronto.`.
- Roda na VM: editar, `node --check docs/assets/js/*.js`, servir e printar a UI. Não é verificável lá: a URL publicada no GitHub Pages (só após merge na `main`).
- Proibido na nuvem: push direto na `main`, qualquer ação de publicação ou deploy do Pages.
- Dev: porta 36512 (`python3 -m http.server`). Suba num grupo próprio e pare pelo PGID, como na skill `print-nuvem`:
  `setsid bash -c 'echo $$ > /tmp/dev.pgid; exec python3 -m http.server 36512 --directory docs' > /tmp/dev.log 2>&1 &`
  e pare com `kill -TERM -- -$(cat /tmp/dev.pgid)`. Nunca mate por nome.
- Skills de verificação ficam em `.claude/skills/` (versionadas).
