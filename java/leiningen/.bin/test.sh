#!/usr/bin/env bash
# test — run the clojure.test suite. Extra args are forwarded to lein test.
# Standalone: self-contained.   e.g. ./.bin/test.sh :only demo-leiningen.core-test
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
LEIN="${LEIN:-lein}"

log "lein test ${*:-}"
"$LEIN" test "$@"
