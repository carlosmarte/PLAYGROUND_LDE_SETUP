#!/usr/bin/env bash
# doctor — verify the JDK + sbt are installed and reachable.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
SBT="${SBT:-sbt}"

rc=0
command -v java >/dev/null 2>&1 && log "java: $(java -version 2>&1 | head -1)" || { warn "java not found — install JDK 17+ ('sdk install java' or https://adoptium.net)"; rc=1; }
command -v "$SBT" >/dev/null 2>&1 && log "sbt: $("$SBT" --script-version 2>/dev/null || echo 'installed')" || { warn "sbt not found — install ('sdk install sbt' or https://www.scala-sbt.org)"; rc=1; }
[ -f project/build.properties ] && log "pinned sbt: $(grep -h sbt.version project/build.properties)" || true

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
