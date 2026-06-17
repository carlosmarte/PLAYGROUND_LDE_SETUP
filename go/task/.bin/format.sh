#!/usr/bin/env bash
# format — rewrite sources to canonical Go style with gofmt (mutating).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

log "gofmt -w ."
gofmt -w .
