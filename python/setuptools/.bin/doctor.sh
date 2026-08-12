#!/usr/bin/env bash
# doctor — verify the setuptools toolchain (and the C build toolchain) is reachable.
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
"$PY" -c 'import setuptools; print(setuptools.__version__)' >/dev/null 2>&1 \
  && log "setuptools: $("$PY" -c 'import setuptools; print(setuptools.__version__)')" \
  || warn "setuptools not importable from $PY — run ./.bin/setup.sh"
"$PY" -m pip --version >/dev/null 2>&1 && log "pip: $("$PY" -m pip --version 2>&1)" || { warn "pip not available"; rc=1; }
[ -x "$VENV/bin/python" ] && log "venv: $VENV" || warn "venv $VENV not created yet (run ./.bin/setup.sh)"

# C toolchain — only required for the optional extension.
if command -v cc >/dev/null 2>&1; then
  log "cc: $(cc --version 2>&1 | head -1)"
else
  warn "no C compiler on PATH — the optional extension cannot be built"
  warn "  macOS: xcode-select --install   Debian/Ubuntu: apt install build-essential python3-dev"
fi
"$PY" -c 'import sysconfig,os; p=sysconfig.get_paths()["include"]; raise SystemExit(0 if os.path.exists(os.path.join(p,"Python.h")) else 1)' 2>/dev/null \
  && log "Python.h: present (extension builds will work)" \
  || warn "Python.h missing — install the python3-dev / python3-devel headers to build extensions"

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
