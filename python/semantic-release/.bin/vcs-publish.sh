#!/usr/bin/env bash
# vcs-publish — attach the built artifacts to the GitHub release for the current tag.
# Standalone: self-contained. This is semantic-release's own `publish` command; it talks
# to the *VCS* (GitHub releases), not to PyPI. Use ./.bin/publish.sh for PyPI.
# Requires GH_TOKEN / GITHUB_TOKEN.
set -euo pipefail
log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PSR="$VENV/bin/semantic-release"; [ -x "$PSR" ] || PSR="semantic-release"

[ -n "${GH_TOKEN:-}${GITHUB_TOKEN:-}" ] || die "GH_TOKEN/GITHUB_TOKEN required to upload release assets"
ls dist/* >/dev/null 2>&1 || die "dist/ is empty — run ./.bin/build.sh first"

log "semantic-release publish (uploads dist/* to the GitHub release)"
"$PSR" publish "$@"
