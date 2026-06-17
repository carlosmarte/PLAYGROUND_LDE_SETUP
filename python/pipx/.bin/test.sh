#!/usr/bin/env bash
# test — run pytest from the project's pipx venv (injected with --include-apps in setup).
# Extra args forwarded to pytest. Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

command -v pytest >/dev/null 2>&1 || die "pytest not on PATH — run ./.bin/setup.sh (it injects pytest into the project's pipx venv)"
log "pytest ${*:-}"
pytest "$@"
