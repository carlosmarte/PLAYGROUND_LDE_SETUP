#!/usr/bin/env bash
# doctor — verify Node + pnpm are installed and reachable.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PNPM="${PNPM:-pnpm}"

rc=0
command -v node >/dev/null 2>&1 && log "node: $(node --version)" || { warn "node not found — install Node >=18 (nvm/Volta/fnm or https://nodejs.org)"; rc=1; }
command -v "$PNPM" >/dev/null 2>&1 && log "pnpm: $("$PNPM" --version)" || { warn "pnpm not found — enable it: corepack enable && corepack prepare pnpm@latest --activate"; rc=1; }
command -v corepack >/dev/null 2>&1 && log "corepack: $(corepack --version)" || warn "corepack not found (ships with Node >=16.9; it enables pnpm without a global install)"

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
