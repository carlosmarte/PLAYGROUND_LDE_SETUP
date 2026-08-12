#!/usr/bin/env bash
# doctor — verify the Hatch toolchain is installed and reachable.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
HATCH="${HATCH:-hatch}"

rc=0
command -v "$HATCH" >/dev/null 2>&1 && log "hatch: $("$HATCH" --version 2>&1)" || { warn "hatch not found — install: pipx install hatch (or uv tool install hatch)"; rc=1; }
command -v python3 >/dev/null 2>&1 && log "python: $(python3 --version 2>&1)" || warn "python3 not found"
command -v pipx >/dev/null 2>&1 && log "pipx: $(pipx --version 2>&1)" || warn "pipx not found (optional — the recommended way to install hatch)"

if command -v "$HATCH" >/dev/null 2>&1; then
  log "project envs:"; "$HATCH" env show --ascii 2>/dev/null || warn "no project detected in $ROOT"
fi

case ":$PATH:" in *":$HOME/.local/bin:"*) : ;; *) warn "$HOME/.local/bin is not on PATH (pipx/hatch install there)";; esac

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
