#!/usr/bin/env bash
# doctor — verify python + pip + the local venv.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"

rc=0
command -v "$PYTHON" >/dev/null 2>&1 && log "python: $("$PYTHON" --version 2>&1)" || { warn "python3 not found"; rc=1; }
"$PYTHON" -m pip --version >/dev/null 2>&1 && log "pip: $("$PYTHON" -m pip --version 2>&1)" || { warn "pip not available (python -m ensurepip)"; rc=1; }
if [ -x ".venv/bin/python" ]; then log "venv: .venv ($(.venv/bin/python --version 2>&1))"; else warn ".venv not created yet — run ./.bin/setup.sh"; fi

case ":$PATH:" in *":$HOME/.local/bin:"*) : ;; *) warn "\$HOME/.local/bin is not on PATH";; esac

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
