#!/usr/bin/env bash
# setup — enable yarn via corepack (if missing) and install all deps.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
YARN="${YARN:-yarn}"

command -v node >/dev/null 2>&1 || die "node not found — install Node >=18 first (nvm/Volta/fnm or https://nodejs.org)"

if ! command -v "$YARN" >/dev/null 2>&1; then
  log "enabling yarn via corepack"
  corepack enable >/dev/null 2>&1 || die "corepack unavailable — enable yarn manually (https://yarnpkg.com/getting-started/install)"
fi

log "yarn install"
"$YARN" install

log "done — run './.bin/test.sh' or 'make test'"
