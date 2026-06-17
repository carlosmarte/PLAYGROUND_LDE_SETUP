#!/usr/bin/env bash
# publish — build via Nx, then publish to the npm registry.
#   ./.bin/publish.sh           -> npm publish
#   ./.bin/publish.sh --test    -> dry-run (print what would ship; uploads nothing)
# Auth comes from the environment / ~/.npmrc (NODE_AUTH_TOKEN, or `npm login`).
# Nothing secret is stored in this repo. (Nx Release — `nx release publish` — is the
# richer option once you outgrow a single package.)
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
NPM="${NPM:-npm}"

DRY=()
case "${1:-}" in
  --test|-t) DRY=(--dry-run); log "target: dry-run (nothing will be uploaded)";;
  "")        log "target: npm registry";;
  *)         echo "usage: $0 [--test]" >&2; exit 2;;
esac

log "nx build demo (integrity artifact)"
node_modules/.bin/nx build demo
log "npm publish"
"$NPM" publish "${DRY[@]}"
