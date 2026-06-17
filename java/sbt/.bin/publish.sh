#!/usr/bin/env bash
# publish — deploy artifacts to the configured repository.
#   ./.bin/publish.sh           -> sbt publish       (remote; publishTo in build.sbt)
#   ./.bin/publish.sh --test    -> sbt publishLocal   (local ~/.ivy2; uploads nothing)
# Credentials come from the environment (GITHUB_ACTOR / GITHUB_TOKEN). Nothing secret in repo.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
SBT="${SBT:-sbt}"

case "${1:-}" in
  --test|-t)
    log "sbt publishLocal (local ~/.ivy2; nothing uploaded)"
    "$SBT" -batch clean publishLocal
    ;;
  "")
    log "sbt publish (remote)"
    "$SBT" -batch clean publish
    ;;
  *)
    echo "usage: $0 [--test]" >&2; exit 2;;
esac
