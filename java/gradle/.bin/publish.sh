#!/usr/bin/env bash
# publish — deploy artifacts to the configured repository.
#   ./.bin/publish.sh           -> gradle publish              (remote; see build.gradle.kts)
#   ./.bin/publish.sh --test    -> gradle publishToMavenLocal  (local ~/.m2; uploads nothing)
# Credentials come from the environment (GITHUB_ACTOR / GITHUB_TOKEN). Nothing secret in repo.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GRADLE="${GRADLE:-}"; if [ -z "$GRADLE" ]; then if [ -x ./gradlew ]; then GRADLE=./gradlew; else GRADLE=gradle; fi; fi

case "${1:-}" in
  --test|-t)
    log "gradle publishToMavenLocal (local ~/.m2; nothing uploaded)"
    "$GRADLE" --console=plain clean publishToMavenLocal
    ;;
  "")
    log "gradle publish (remote)"
    "$GRADLE" --console=plain clean publish
    ;;
  *)
    echo "usage: $0 [--test]" >&2; exit 2;;
esac
