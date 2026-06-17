#!/usr/bin/env bash
# clean — remove build output (target/).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
MVN="${MVN:-}"; if [ -z "$MVN" ]; then if [ -x ./mvnw ]; then MVN=./mvnw; else MVN=mvn; fi; fi

log "removing build output"
command -v "$MVN" >/dev/null 2>&1 && "$MVN" -q clean || true
rm -rf target
log "clean"
