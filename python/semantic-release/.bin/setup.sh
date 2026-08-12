#!/usr/bin/env bash
# setup — create .venv and install the project plus the release toolchain.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
VENV="${VENV:-.venv}"

command -v "$PYTHON" >/dev/null 2>&1 || die "python3 not found"
[ -x "$VENV/bin/python" ] || { log "creating $VENV"; "$PYTHON" -m venv "$VENV"; }
PY="$VENV/bin/python"

log "upgrading pip"
"$PY" -m pip install --upgrade pip
log "installing project (editable) + dev extras (semantic-release, build, twine)"
"$PY" -m pip install -e ".[dev]"

git rev-parse --is-inside-work-tree >/dev/null 2>&1 \
  || warn "not a git repository — run 'git init' before attempting a release"

log "done — './.bin/version.sh' previews the next version, './.bin/release.sh --dry-run' rehearses one"
