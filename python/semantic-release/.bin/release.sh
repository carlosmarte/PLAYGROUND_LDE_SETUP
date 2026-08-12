#!/usr/bin/env bash
# release — the whole automated release, driven entirely by the commit messages.
# Standalone: self-contained.
#
#   ./.bin/release.sh --dry-run   rehearse: print every action, change nothing (--noop)
#   ./.bin/release.sh --local     bump, changelog, commit and tag, but do not push
#   ./.bin/release.sh             the real thing: bump -> changelog -> commit -> tag
#                                 -> push -> build -> GitHub release
#   ./.bin/release.sh --patch     force a bump level (--major | --minor | --patch)
#
# A GitHub release needs GH_TOKEN (or GITHUB_TOKEN) in the environment. Nothing secret
# is stored in this repo. Releasing is *not* idempotent — rehearse with --dry-run first.
set -euo pipefail
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
VENV="${VENV:-.venv}"
PSR="$VENV/bin/semantic-release"; [ -x "$PSR" ] || PSR="semantic-release"
# build_command in pyproject.toml calls plain `python`, so put the venv first on PATH.
[ -d "$VENV/bin" ] && export PATH="$ROOT/$VENV/bin:$PATH"

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "not a git repository"

ROOT_OPTS=(); VERSION_OPTS=()
for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) ROOT_OPTS+=(--noop);;
    --local)      VERSION_OPTS+=(--no-push --no-vcs-release);;
    --major|--minor|--patch|--prerelease|--as-prerelease|--skip-build) VERSION_OPTS+=("$arg");;
    *) echo "usage: $0 [--dry-run] [--local] [--major|--minor|--patch|--prerelease] [--skip-build]" >&2; exit 2;;
  esac
done

if [ ${#ROOT_OPTS[@]} -eq 0 ]; then
  [ -z "$(git status --porcelain)" ] || die "working tree is dirty — commit or stash first"
  [ -n "${GH_TOKEN:-}${GITHUB_TOKEN:-}" ] || warn "no GH_TOKEN/GITHUB_TOKEN — the GitHub release step will be skipped"
fi

log "semantic-release ${ROOT_OPTS[*]:-} version ${VERSION_OPTS[*]:-}"
"$PSR" ${ROOT_OPTS[@]+"${ROOT_OPTS[@]}"} version ${VERSION_OPTS[@]+"${VERSION_OPTS[@]}"}

if [ ${#ROOT_OPTS[@]} -eq 0 ]; then
  log "released — 'make publish' (or CI) uploads dist/* to PyPI"
fi
