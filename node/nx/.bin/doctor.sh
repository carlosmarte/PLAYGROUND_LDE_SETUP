#!/usr/bin/env bash
# doctor — verify Node + npm + Nx are reachable.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
NPM="${NPM:-npm}"

rc=0
command -v node >/dev/null 2>&1 && log "node: $(node --version)" || { warn "node not found — install Node >=18 (nvm/Volta/fnm or https://nodejs.org)"; rc=1; }
command -v "$NPM" >/dev/null 2>&1 && log "npm: $("$NPM" --version)" || { warn "npm not found — it ships with Node"; rc=1; }
if [ -x node_modules/.bin/nx ]; then
  log "nx: $(node_modules/.bin/nx --version 2>/dev/null | tr '\n' ' ')"
else
  warn "nx not installed yet — run setup ('npm install' brings in the nx dev dependency)"
fi

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
