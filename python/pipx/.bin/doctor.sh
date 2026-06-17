#!/usr/bin/env bash
# doctor — verify pipx is installed, on PATH, and what it manages.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
PIPX="${PIPX:-pipx}"

rc=0
command -v "$PYTHON" >/dev/null 2>&1 && log "python: $("$PYTHON" --version 2>&1)" || { warn "python3 not found"; rc=1; }
if command -v "$PIPX" >/dev/null 2>&1; then
  log "pipx: $("$PIPX" --version 2>&1)"
  log "pipx-managed:"; "$PIPX" list --short 2>/dev/null | sed 's/^/    /' || true
else
  warn "pipx not found — install: python3 -m pip install --user pipx && python3 -m pipx ensurepath"; rc=1
fi
case ":$PATH:" in *":$HOME/.local/bin:"*) : ;; *) warn "\$HOME/.local/bin is not on PATH — run 'pipx ensurepath'";; esac

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
