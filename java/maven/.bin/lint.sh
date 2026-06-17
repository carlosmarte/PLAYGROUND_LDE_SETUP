#!/usr/bin/env bash
# lint — Spotless format check (google-java-format). Read-only.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
MVN="${MVN:-}"; if [ -z "$MVN" ]; then if [ -x ./mvnw ]; then MVN=./mvnw; else MVN=mvn; fi; fi

log "spotless:check"
"$MVN" -q spotless:check
