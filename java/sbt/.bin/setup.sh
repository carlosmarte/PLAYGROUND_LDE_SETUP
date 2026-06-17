#!/usr/bin/env bash
# setup — resolve all dependencies (downloads the pinned sbt + Scala on first run).
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
SBT="${SBT:-sbt}"

command -v java >/dev/null 2>&1 || die "java not found — install JDK 17+ first ('sdk install java' or https://adoptium.net)"
command -v "$SBT" >/dev/null 2>&1 || die "sbt not found — install it ('sdk install sbt') then re-run setup"

log "sbt update (resolve dependencies)"
"$SBT" -batch update

log "done — run './.bin/test.sh' or 'make test'"
