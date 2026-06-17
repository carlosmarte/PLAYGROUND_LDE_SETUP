#!/usr/bin/env bash
# lint — ruff check + format check (+ mypy if available), using .venv tools.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
tool(){ if [ -x ".venv/bin/$1" ]; then echo ".venv/bin/$1"; else echo "$1"; fi; }

log "ruff check"
"$(tool ruff)" check .
log "ruff format --check"
"$(tool ruff)" format --check .
if [ -x ".venv/bin/mypy" ]; then
  log "mypy"
  "$(tool mypy)" src
fi
