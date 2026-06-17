#!/usr/bin/env bash
# doctor — verify the uv toolchain is installed and reachable.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
UV="${UV:-uv}"

rc=0
command -v "$UV" >/dev/null 2>&1 && log "uv: $("$UV" --version 2>&1)" || { warn "uv not found — install: curl -LsSf https://astral.sh/uv/install.sh | sh"; rc=1; }
command -v "$UV" >/dev/null 2>&1 && log "python (via uv): $("$UV" run python --version 2>&1 || echo 'no project env yet')"

for d in "$HOME/.local/bin" "$HOME/.cargo/bin"; do
  case ":$PATH:" in *":$d:"*) : ;; *) warn "$d is not on PATH (uv may install there)";; esac
done

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
