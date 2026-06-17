#!/usr/bin/env bash
# publish — deploy artifacts to the configured repository.
#   ./.bin/publish.sh           -> mvn deploy   (remote; distributionManagement in pom.xml)
#   ./.bin/publish.sh --test    -> mvn install  (local ~/.m2 only; uploads nothing)
# Credentials come from ~/.m2/settings.xml or the environment. Nothing secret is in this repo.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
MVN="${MVN:-}"; if [ -z "$MVN" ]; then if [ -x ./mvnw ]; then MVN=./mvnw; else MVN=mvn; fi; fi

case "${1:-}" in
  --test|-t)
    log "mvn clean install (local ~/.m2; nothing uploaded)"
    "$MVN" -q clean install -DskipTests
    ;;
  "")
    log "mvn clean deploy (remote)"
    "$MVN" -q clean deploy -DskipTests
    ;;
  *)
    echo "usage: $0 [--test]" >&2; exit 2;;
esac
