#!/usr/bin/env bash
# doctor — verify the Poetry toolchain is installed and reachable.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
POETRY="${POETRY:-poetry}"

rc=0
command -v "$PYTHON" >/dev/null 2>&1 && log "python: $("$PYTHON" --version 2>&1)" || { warn "python3 not found"; rc=1; }
command -v "$POETRY" >/dev/null 2>&1 && log "poetry: $("$POETRY" --version 2>&1)" || { warn "poetry not found — install: curl -sSL https://install.python-poetry.org | python3 -"; rc=1; }

case ":$PATH:" in
  *":$HOME/.local/bin:"*) : ;;
  *) warn "\$HOME/.local/bin is not on PATH (Poetry/pipx installs land there)";;
esac

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
