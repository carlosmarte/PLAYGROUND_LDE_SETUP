#!/usr/bin/env bash
# setup — install pipx (if missing) and provision the pipx-isolated toolchain.
#
# Strategy (pipx-native): lint/build/publish tools are standalone pipx apps; pytest is
# injected into the editable-installed project's own isolated venv so it can import the
# package under test. (pipx manages CLI apps, not project libraries — this is the idiom.)
# Standalone: self-contained; safe to re-run (idempotent).
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
PYTHON="${PYTHON:-python3}"
PIPX="${PIPX:-pipx}"
APP="${APP:-demo-pipx}"

command -v "$PYTHON" >/dev/null 2>&1 || die "python3 is required"

if ! command -v "$PIPX" >/dev/null 2>&1; then
  log "installing pipx (user install)"
  "$PYTHON" -m pip install --user pipx
  "$PYTHON" -m pipx ensurepath
  export PATH="$HOME/.local/bin:$PATH"
  PIPX="$PYTHON -m pipx"
fi

log "installing standalone lint tool (ruff)"
$PIPX install --force ruff

log "installing project ($APP) editable as an isolated app"
$PIPX install --force --editable .

log "injecting pytest into $APP's venv (exposed on PATH)"
$PIPX inject --include-apps "$APP" pytest

log "done — 'ruff' and 'pytest' are now on PATH (~/.local/bin); build/twine run via 'pipx run'"
