#!/usr/bin/env bash
# test — run the MUnit suite. Extra args are passed as sbt commands.
# Standalone: self-contained.   e.g. ./.bin/test.sh 'testOnly *GreeterSuite'
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
SBT="${SBT:-sbt}"

if [ "$#" -gt 0 ]; then
  log "sbt $*"
  "$SBT" -batch "$@"
else
  log "sbt test"
  "$SBT" -batch test
fi
