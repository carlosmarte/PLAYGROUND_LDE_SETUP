#!/usr/bin/env bash
# clean — remove build artifacts, compiled extensions and tool caches (keeps .venv).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

log "removing build artifacts + caches"
rm -rf dist build ./*.egg-info src/*.egg-info \
       .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov
find src \( -name '*.so' -o -name '*.pyd' \) -delete 2>/dev/null || true
find . -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true
log "clean"
