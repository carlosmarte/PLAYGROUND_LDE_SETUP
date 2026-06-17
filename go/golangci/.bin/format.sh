#!/usr/bin/env bash
# format — rewrite sources with gofmt, goimports (if present) and golangci-lint --fix.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GOLANGCI="${GOLANGCI:-golangci-lint}"

log "gofmt -w ."
gofmt -w .
if command -v goimports >/dev/null 2>&1; then
  log "goimports -w ."
  goimports -w .
fi
if command -v "$GOLANGCI" >/dev/null 2>&1; then
  log "golangci-lint run --fix"
  "$GOLANGCI" run --fix ./... || true
fi
