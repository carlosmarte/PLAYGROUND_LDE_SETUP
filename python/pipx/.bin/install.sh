#!/usr/bin/env bash
# install — refresh the project install + injected pytest in its pipx venv.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PIPX="${PIPX:-pipx}"
APP="${APP:-demo-pipx}"

log "reinstalling $APP (editable)"
"$PIPX" install --force --editable .
log "re-injecting pytest"
"$PIPX" inject --include-apps "$APP" pytest
command -v ruff >/dev/null 2>&1 || "$PIPX" install ruff
