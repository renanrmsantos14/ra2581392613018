#!/usr/bin/env bash
# Preparo da VM das sessões cloud do Claude Code. Chamado pelo hook SessionStart
# (.claude/hooks/session-start.sh). Site estático (HTML/CSS/JS puros em docs/): não há dependências
# para instalar, só confere as ferramentas de servir, validar e printar. Idempotente.
set -euo pipefail
log() { printf '\n[cloud-setup] %s\n' "$*"; }

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT"

[ -f docs/index.html ] || { echo "[cloud-setup] ERRO: docs/index.html ausente." >&2; exit 1; }
command -v python3 >/dev/null || { echo "[cloud-setup] ERRO: python3 ausente (necessário para servir docs/)." >&2; exit 1; }

# O shell da sessão não lê ~/.bashrc: o PATH do Node vai pelo arquivo de ambiente da sessão.
if command -v node >/dev/null; then
  log "Node $(node -v)"
  if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
    echo "export PATH=\"$(dirname "$(command -v node)"):\$PATH\"" >> "$CLAUDE_ENV_FILE"
  fi
  node --check docs/assets/js/content.js
  node --check docs/assets/js/main.js
else
  log "AVISO: node ausente; sem checagem de sintaxe do JS"
fi

# Chromium da imagem (o CDN do Playwright é bloqueado na VM; não baixe nada).
if compgen -G "${PLAYWRIGHT_BROWSERS_PATH:-/nonexistent}/chromium*" >/dev/null; then
  log "Chromium da imagem em $PLAYWRIGHT_BROWSERS_PATH (print: skill print-nuvem)"
else
  log "AVISO: Chromium não encontrado; sem print nesta VM"
fi

log "Pronto. Site estático, servir com: python3 -m http.server 36512 --directory docs"
