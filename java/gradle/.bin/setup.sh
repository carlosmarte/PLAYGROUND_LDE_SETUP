#!/usr/bin/env bash
# setup — bootstrap the Gradle wrapper (if possible) and resolve all dependencies.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

command -v java >/dev/null 2>&1 || die "java not found — install JDK 17+ first ('sdk install java' or https://adoptium.net)"

# Bootstrap the wrapper from the system gradle so later runs are version-pinned.
if [ ! -x ./gradlew ] && command -v gradle >/dev/null 2>&1; then
  log "generating Gradle wrapper (./gradlew)"
  gradle --console=plain --quiet wrapper || warn "could not generate wrapper; continuing with system gradle"
fi

GRADLE="${GRADLE:-}"; if [ -z "$GRADLE" ]; then if [ -x ./gradlew ]; then GRADLE=./gradlew; else GRADLE=gradle; fi; fi
command -v "$GRADLE" >/dev/null 2>&1 || die "gradle not found — install it ('sdk install gradle') then re-run setup"

log "resolving dependencies"
"$GRADLE" --console=plain --quiet dependencies >/dev/null

log "done — run './.bin/test.sh' or 'make test'"
