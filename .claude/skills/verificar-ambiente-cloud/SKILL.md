---
name: verificar-ambiente-cloud
description: "Verifica o preparo da VM das sessões cloud do Claude Code neste site estático: hook SessionStart (.claude/hooks/session-start.sh + .claude/settings.json) que roda scripts/cloud-setup.sh. Use após mudar esses arquivos, o .gitignore de .claude/ ou a seção 'Ambiente cloud' do CLAUDE.md."
---
# Verificar ambiente cloud

## Cobre
`scripts/cloud-setup.sh`, `.claude/hooks/session-start.sh`, `.claude/settings.json` (hook `startup|resume`, timeout 600 s), `.gitignore` (exceções de `.claude/`), `.gitattributes`. Site estático: o setup só confere ferramentas e a sintaxe do JS; o hook não faz nada fora da nuvem (`CLAUDE_CODE_REMOTE` diferente de `true`).

## Roteiro A, rápido (qualquer máquina, sem instalar nada)
1. `bash -n scripts/cloud-setup.sh && bash -n .claude/hooks/session-start.sh && node -e 'JSON.parse(require("fs").readFileSync(".claude/settings.json"))'` sem saída.
2. Fora da nuvem: `env -u CLAUDE_CODE_REMOTE bash .claude/hooks/session-start.sh; echo $?` → sem saída, exit 0.
3. Simulando a nuvem: `CLAUDE_CODE_REMOTE=true CLAUDE_ENV_FILE=$(mktemp) bash .claude/hooks/session-start.sh` → última linha `[cloud-setup] Pronto. ...`, exit 0.

## Roteiro B, definitivo (sessão cloud nova, depois do merge na `main`)
Ambiente "Padrão", somente leitura: não rode o setup à mão.
- `/tmp/cloud-setup.log` termina em `Pronto.`, sem `ERRO` ou `FALHOU`; a mensagem `[cloud-setup] Pronto.` aparece no contexto inicial.
- Servir: `setsid bash -c 'echo $$ > /tmp/dev.pgid; exec python3 -m http.server 36512 --directory docs' > /tmp/dev.log 2>&1 &`; `curl -sf http://localhost:36512/ | head -c 100` responde.
- Print com o Chromium da imagem (skill `print-nuvem`); depois pare por `kill -TERM -- -$(cat /tmp/dev.pgid)`.

## Armadilhas
- O CDN do Playwright é bloqueado na VM: use o Chromium da imagem (`$PLAYWRIGHT_BROWSERS_PATH`).
- Matar o PID e não o grupo deixa o servidor vivo.
