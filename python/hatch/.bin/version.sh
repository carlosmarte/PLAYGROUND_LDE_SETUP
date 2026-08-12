#!/usr/bin/env bash
# version — show the project version, or bump it in place.
# Standalone: self-contained. The version lives in src/demo_hatch/__init__.py
# ([tool.hatch.version] path), so a bump edits the package, not this script.
#   ./.bin/version.sh            -> print current version
#   ./.bin/version.sh minor      -> bump (major | minor | patch | dev | 1.2.3 | ...)
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
HATCH="${HATCH:-hatch}"

if [ $# -eq 0 ]; then
  "$HATCH" version
else
  log "hatch version $*"
  "$HATCH" version "$@"
fi
