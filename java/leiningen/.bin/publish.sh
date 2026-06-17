#!/usr/bin/env bash
# publish — deploy artifacts to the configured repository.
#   ./.bin/publish.sh           -> lein deploy github   (remote; :deploy-repositories)
#   ./.bin/publish.sh --test    -> lein install         (local ~/.m2; uploads nothing)
# Credentials come from the environment (GITHUB_ACTOR / GITHUB_TOKEN). Nothing secret in repo.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
LEIN="${LEIN:-lein}"

case "${1:-}" in
  --test|-t)
    log "lein install (local ~/.m2; nothing uploaded)"
    "$LEIN" install
    ;;
  "")
    log "lein deploy github (remote)"
    "$LEIN" deploy github
    ;;
  *)
    echo "usage: $0 [--test]" >&2; exit 2;;
esac
