#!/usr/bin/env bash
# setup — install all deps (Nx + tooling) from scratch via npm.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
NPM="${NPM:-npm}"

command -v node >/dev/null 2>&1 || die "node not found — install Node >=18 first (nvm/Volta/fnm or https://nodejs.org)"
command -v "$NPM" >/dev/null 2>&1 || die "npm not found — it ships with Node; reinstall Node"

log "npm install (brings in nx + prettier)"
"$NPM" install

log "done — run './.bin/test.sh' or 'make test'"
