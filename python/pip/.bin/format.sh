#!/usr/bin/env bash
# format — auto-format with ruff and apply safe lint fixes, using .venv tools.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
tool(){ if [ -x ".venv/bin/$1" ]; then echo ".venv/bin/$1"; else echo "$1"; fi; }

log "ruff format"
"$(tool ruff)" format .
log "ruff check --fix"
"$(tool ruff)" check --fix .
