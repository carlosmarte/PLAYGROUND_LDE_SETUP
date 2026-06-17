#!/usr/bin/env bash
# build — clean + assemble a jar into build/libs/ (tests run via the test verb).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GRADLE="${GRADLE:-}"; if [ -z "$GRADLE" ]; then if [ -x ./gradlew ]; then GRADLE=./gradlew; else GRADLE=gradle; fi; fi

log "gradle clean assemble"
"$GRADLE" --console=plain clean assemble
ls -la build/libs/*.jar
