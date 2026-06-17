#!/usr/bin/env bash
# test — run the JUnit suite. Extra args are forwarded to Gradle.
# Standalone: self-contained.   e.g. ./.bin/test.sh --tests '*greetNamed'
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GRADLE="${GRADLE:-}"; if [ -z "$GRADLE" ]; then if [ -x ./gradlew ]; then GRADLE=./gradlew; else GRADLE=gradle; fi; fi

log "gradle test ${*:-}"
"$GRADLE" --console=plain test "$@"
