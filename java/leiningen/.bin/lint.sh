#!/usr/bin/env bash
# lint — cljfmt format check (lein-cljfmt). Read-only.
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
LEIN="${LEIN:-lein}"

log "lein cljfmt check"
"$LEIN" cljfmt check
