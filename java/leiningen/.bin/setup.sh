#!/usr/bin/env bash
# setup — resolve all dependencies (downloads Clojure + plugins on first run).
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
LEIN="${LEIN:-lein}"

command -v java >/dev/null 2>&1 || die "java not found — install JDK 17+ first ('sdk install java' or https://adoptium.net)"
command -v "$LEIN" >/dev/null 2>&1 || die "leiningen not found — install it ('sdk install leiningen') then re-run setup"

log "lein deps"
"$LEIN" deps

log "done — run './.bin/test.sh' or 'make test'"
