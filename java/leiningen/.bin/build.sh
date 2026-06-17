#!/usr/bin/env bash
# build — clean + package a jar into target/ (tests run via the test verb).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
LEIN="${LEIN:-lein}"

log "lein clean + jar"
"$LEIN" clean
"$LEIN" jar
ls -la target/*.jar
