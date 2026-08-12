#!/usr/bin/env bash
# version — ask the commit history what the next version is. Changes nothing.
# Standalone: self-contained.
#   ./.bin/version.sh           -> the next version implied by the commits
#   ./.bin/version.sh --tag     -> the same, as a tag (v1.2.3)
#   ./.bin/version.sh --last    -> the last released version
set -euo pipefail
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PSR="$VENV/bin/semantic-release"; [ -x "$PSR" ] || PSR="semantic-release"

case "${1:-}" in
  --tag)  FLAG=--print-tag;          label="next tag";;
  --last) FLAG=--print-last-released; label="last released version";;
  "")     FLAG=--print;              label="next version";;
  *)      echo "usage: $0 [--tag|--last]" >&2; exit 2;;
esac

log "$label (from the commit history)"
out="$("$PSR" version "$FLAG" 2>/dev/null || true)"
if [ -n "$out" ]; then
  printf '%s\n' "$out"
else
  log "nothing to release — no fix/feat/breaking commits since the last tag"
fi
