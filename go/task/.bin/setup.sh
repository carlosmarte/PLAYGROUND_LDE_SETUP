#!/usr/bin/env bash
# setup — verify Go, download modules, and install the go-task runner if missing.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GO="${GO:-go}"
TASK="${TASK:-task}"

command -v "$GO" >/dev/null 2>&1 || die "go not found — install from https://go.dev/dl/ (or 'brew install go')"

log "downloading modules"
"$GO" mod download

if ! command -v "$TASK" >/dev/null 2>&1; then
  log "installing go-task (go install)"
  "$GO" install github.com/go-task/task/v3/cmd/task@latest
fi

log "done — run 'task test' or './.bin/test.sh'"
