#!/usr/bin/env bash
# build — clean + package a jar into target/scala-3.x/ (tests run via the test verb).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
SBT="${SBT:-sbt}"

log "sbt clean package"
"$SBT" -batch clean package
ls -la target/scala-*/*.jar
