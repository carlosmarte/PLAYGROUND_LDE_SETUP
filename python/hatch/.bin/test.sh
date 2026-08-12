#!/usr/bin/env bash
# test — run the suite in the hatch-test environment. Extra args go to pytest.
# Standalone: self-contained.   e.g. ./.bin/test.sh -k smoke -q
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
HATCH="${HATCH:-hatch}"

log "hatch test ${*:-}"
"$HATCH" test "$@"
