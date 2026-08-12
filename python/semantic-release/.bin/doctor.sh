#!/usr/bin/env bash
# doctor — verify the python-semantic-release toolchain and the release preconditions.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
# Release-specific: the *commit history* is the input to this tool, so a git repo with
# conventional commits is as much a prerequisite as the binary itself.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
VENV="${VENV:-.venv}"
PSR="$VENV/bin/semantic-release"; [ -x "$PSR" ] || PSR="semantic-release"

rc=0
command -v "$PYTHON" >/dev/null 2>&1 && log "python: $("$PYTHON" --version 2>&1)" || { warn "python3 not found"; rc=1; }
command -v git >/dev/null 2>&1 && log "git: $(git --version 2>&1)" || { warn "git not found — the commit history is this tool's only input"; rc=1; }
command -v "$PSR" >/dev/null 2>&1 || [ -x "$PSR" ] \
  && log "semantic-release: $("$PSR" --version 2>&1)" \
  || { warn "semantic-release not installed — run ./.bin/setup.sh"; rc=1; }

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  log "repo: $(git rev-parse --show-toplevel)"
  log "branch: $(git rev-parse --abbrev-ref HEAD)"
  last_tag="$(git describe --tags --abbrev=0 2>/dev/null || echo '<none>')"
  log "last tag: $last_tag"
  if [ "$last_tag" = "<none>" ]; then
    log "commits: $(git rev-list --count HEAD 2>/dev/null || echo 0) (no tag yet — the first release starts from these)"
  else
    log "commits since $last_tag: $(git rev-list --count "$last_tag"..HEAD 2>/dev/null || echo 0)"
  fi
  git remote get-url origin >/dev/null 2>&1 && log "remote: $(git remote get-url origin)" || warn "no 'origin' remote — releases cannot be pushed"
  [ -z "$(git status --porcelain)" ] || warn "working tree is dirty — semantic-release refuses to release from a dirty tree"
else
  warn "not inside a git repository — semantic-release cannot compute a version"
  rc=1
fi

if [ -n "${GH_TOKEN:-}${GITHUB_TOKEN:-}" ]; then
  log "token: GH_TOKEN/GITHUB_TOKEN present (VCS releases enabled)"
else
  warn "no GH_TOKEN/GITHUB_TOKEN — version bump/tag work locally, but no GitHub release is created"
fi

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
