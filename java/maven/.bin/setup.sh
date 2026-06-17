#!/usr/bin/env bash
# setup — bootstrap the Maven wrapper (if possible) and resolve all dependencies.
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"

command -v java >/dev/null 2>&1 || die "java not found — install JDK 17+ first ('sdk install java' or https://adoptium.net)"

# Bootstrap the wrapper from the system mvn so later runs are version-pinned.
if [ ! -x ./mvnw ] && command -v mvn >/dev/null 2>&1; then
  log "generating Maven wrapper (./mvnw)"
  mvn -N -q wrapper:wrapper || warn "could not generate wrapper; continuing with system mvn"
fi

MVN="${MVN:-}"; if [ -z "$MVN" ]; then if [ -x ./mvnw ]; then MVN=./mvnw; else MVN=mvn; fi; fi
command -v "$MVN" >/dev/null 2>&1 || die "maven not found — install it ('sdk install maven') then re-run setup"

log "resolving dependencies (offline-ready)"
"$MVN" -q dependency:go-offline

log "done — run './.bin/test.sh' or 'make test'"
