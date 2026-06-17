#!/usr/bin/env bash
# publish — build then publish to the npm registry.
#   ./.bin/publish.sh           -> publish to the configured registry
#   ./.bin/publish.sh --test    -> dry-run (print what would ship; uploads nothing)
# Auth comes from the environment / ~/.npmrc (NODE_AUTH_TOKEN, or `npm login`).
# Nothing secret is stored in this repo.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PNPM="${PNPM:-pnpm}"

DRY=()
case "${1:-}" in
  --test|-t) DRY=(--dry-run); log "target: dry-run (nothing will be uploaded)";;
  "")        log "target: npm registry";;
  *)         echo "usage: $0 [--test]" >&2; exit 2;;
esac

log "cleaning dist/ + pnpm pack (integrity check)"
rm -rf dist && mkdir -p dist
"$PNPM" pack --pack-destination dist
log "pnpm publish"
"$PNPM" publish --no-git-checks "${DRY[@]}"
