#!/usr/bin/env bash
# build — clean + package a jar into target/ (tests run via the test verb).
# Standalone: self-contained.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
MVN="${MVN:-}"; if [ -z "$MVN" ]; then if [ -x ./mvnw ]; then MVN=./mvnw; else MVN=mvn; fi; fi

log "mvn clean package -DskipTests"
"$MVN" -q clean package -DskipTests
ls -la target/*.jar
