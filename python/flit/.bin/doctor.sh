#!/usr/bin/env bash
# doctor — verify the Flit toolchain is installed and reachable.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
VENV="${VENV:-.venv}"
FLIT="${FLIT:-flit}"
command -v "$FLIT" >/dev/null 2>&1 || FLIT="$VENV/bin/flit"

rc=0
command -v "$PYTHON" >/dev/null 2>&1 && log "python: $("$PYTHON" --version 2>&1)" || { warn "python3 not found"; rc=1; }
if command -v "$FLIT" >/dev/null 2>&1 || [ -x "$FLIT" ]; then
  log "flit: $("$FLIT" --version 2>&1)"
else
  warn "flit not found — install: pipx install flit"; rc=1
fi
[ -x "$VENV/bin/python" ] && log "venv: $VENV ($("$VENV/bin/python" --version 2>&1))" || warn "venv $VENV not created yet (run ./.bin/setup.sh)"
command -v pipx >/dev/null 2>&1 && log "pipx: $(pipx --version 2>&1)" || warn "pipx not found (optional — the recommended way to install flit)"

case ":$PATH:" in *":$HOME/.local/bin:"*) : ;; *) warn "$HOME/.local/bin is not on PATH (pipx installs there)";; esac

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
