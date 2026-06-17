#!/usr/bin/env bash
# doctor — verify the JDK + Gradle are installed and reachable.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
# Prefer the project wrapper if present (override with GRADLE=...).
GRADLE="${GRADLE:-}"; if [ -z "$GRADLE" ]; then if [ -x ./gradlew ]; then GRADLE=./gradlew; else GRADLE=gradle; fi; fi

rc=0
command -v java >/dev/null 2>&1 && log "java: $(java -version 2>&1 | head -1)" || { warn "java not found — install JDK 17+ ('sdk install java' or https://adoptium.net)"; rc=1; }
if [ "$GRADLE" = ./gradlew ]; then
  log "gradle: wrapper ./gradlew present"
elif command -v gradle >/dev/null 2>&1; then
  log "gradle: $(gradle --version 2>/dev/null | awk '/^Gradle/{print; exit}')"
else
  warn "gradle not found — install ('sdk install gradle') or bootstrap ./gradlew via setup"; rc=1
fi
[ -n "${JAVA_HOME:-}" ] && log "JAVA_HOME=$JAVA_HOME" || warn "JAVA_HOME is not set (some tools rely on it)"

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
