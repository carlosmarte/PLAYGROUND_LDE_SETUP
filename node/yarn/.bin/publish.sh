#!/usr/bin/env bash
# publish — build then publish to the npm registry with yarn (Berry).
#   ./.bin/publish.sh           -> yarn npm publish
#   ./.bin/publish.sh --test    -> dry-run pack (print what would ship; uploads nothing)
# Auth comes from the environment / ~/.yarnrc.yml (npmAuthToken / YARN_NPM_AUTH_TOKEN).
# Nothing secret is stored in this repo.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
YARN="${YARN:-yarn}"

case "${1:-}" in
  --test|-t)
    log "target: dry-run pack (nothing will be uploaded)"
    "$YARN" pack --dry-run
    exit 0;;
  "")
    log "target: npm registry";;
  *)
    echo "usage: $0 [--test]" >&2; exit 2;;
esac

log "cleaning dist/ + yarn pack (integrity check)"
rm -rf dist && mkdir -p dist
"$YARN" pack --out 'dist/%s-%v.tgz'
log "yarn npm publish"
"$YARN" npm publish
