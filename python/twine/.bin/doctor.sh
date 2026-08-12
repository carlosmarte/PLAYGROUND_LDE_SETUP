#!/usr/bin/env bash
# doctor — verify the build + Twine toolchain, and report which credential source is live.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
VENV="${VENV:-.venv}"
PY="$VENV/bin/python"; [ -x "$PY" ] || PY="$PYTHON"

rc=0
command -v "$PYTHON" >/dev/null 2>&1 && log "python: $("$PYTHON" --version 2>&1)" || { warn "python3 not found"; rc=1; }
"$PY" -m twine --version >/dev/null 2>&1 && log "twine: $("$PY" -m twine --version 2>&1 | head -1)" || { warn "twine not installed — run ./.bin/setup.sh"; rc=1; }
"$PY" -m build --version >/dev/null 2>&1 && log "build: $("$PY" -m build --version 2>&1)" || { warn "build not installed — run ./.bin/setup.sh"; rc=1; }
[ -x "$VENV/bin/python" ] && log "venv: $VENV" || warn "venv $VENV not created yet (run ./.bin/setup.sh)"

# Credentials: report the source that will actually be used, never the value.
if [ -n "${TWINE_PASSWORD:-}" ]; then
  log "credentials: TWINE_USERNAME/TWINE_PASSWORD from the environment"
elif [ -f "$HOME/.pypirc" ]; then
  log "credentials: ~/.pypirc"
  perms="$(ls -l "$HOME/.pypirc" | cut -c1-10)"
  case "$perms" in -rw-------) : ;; *) warn "~/.pypirc is $perms — tighten it: chmod 600 ~/.pypirc";; esac
elif "$PY" -c "import keyring" >/dev/null 2>&1; then
  log "credentials: none configured, but keyring is available"
  log "  set one with: keyring set https://upload.pypi.org/legacy/ __token__"
else
  warn "no credentials found — use Trusted Publishing in CI, or see .pypirc.example"
fi

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
