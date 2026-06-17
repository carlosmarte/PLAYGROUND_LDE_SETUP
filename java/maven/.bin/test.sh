#!/usr/bin/env bash
# test — run the JUnit suite via Surefire. Extra args are forwarded to Maven.
# Standalone: self-contained.   e.g. ./.bin/test.sh -Dtest=GreeterTest
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
MVN="${MVN:-}"; if [ -z "$MVN" ]; then if [ -x ./mvnw ]; then MVN=./mvnw; else MVN=mvn; fi; fi

log "mvn test ${*:-}"
"$MVN" test "$@"
