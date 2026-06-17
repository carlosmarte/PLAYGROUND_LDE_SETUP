#!/usr/bin/env bash
# setup — verify Go, download modules, and install golangci-lint if missing.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GO="${GO:-go}"
GOLANGCI="${GOLANGCI:-golangci-lint}"

command -v "$GO" >/dev/null 2>&1 || die "go not found — install from https://go.dev/dl/ (or 'brew install go')"

log "downloading modules"
"$GO" mod download

if ! command -v "$GOLANGCI" >/dev/null 2>&1; then
  bin="$("$GO" env GOBIN)"; [ -n "$bin" ] || bin="$("$GO" env GOPATH)/bin"
  log "installing golangci-lint into $bin (official installer, version-agnostic)"
  curl -sSfL https://raw.githubusercontent.com/golangci/golangci-lint/HEAD/install.sh | sh -s -- -b "$bin"
fi

log "done — run './.bin/test.sh' or 'make test'"
