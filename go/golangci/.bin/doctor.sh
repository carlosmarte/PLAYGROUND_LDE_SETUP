#!/usr/bin/env bash
# doctor — verify the Go toolchain + golangci-lint are installed and reachable.
# Standalone: needs only bash + the tools it checks for. No other repo files required.
set -euo pipefail

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
GO="${GO:-go}"
GOLANGCI="${GOLANGCI:-golangci-lint}"

rc=0
command -v "$GO" >/dev/null 2>&1 && log "go: $("$GO" version 2>&1)" || { warn "go not found — install: https://go.dev/dl/ (or 'brew install go')"; rc=1; }
command -v "$GOLANGCI" >/dev/null 2>&1 && log "golangci-lint: $("$GOLANGCI" --version 2>&1 | head -1)" || warn "golangci-lint not found — run ./.bin/setup.sh to install it"

if command -v "$GO" >/dev/null 2>&1; then
  bin="$("$GO" env GOBIN)"; [ -n "$bin" ] || bin="$("$GO" env GOPATH)/bin"
  log "go install dir: $bin"
  case ":$PATH:" in *":$bin:"*) : ;; *) warn "$bin is not on PATH (go install / golangci-lint land there)";; esac
fi

# --- optional toolchain pin (mise / asdf) — informational, never fatal ------
if [ -f .tool-versions ]; then
  pin="$(grep -vE '^[[:space:]]*(#|$)' .tool-versions | tr '\n' ' ')"
  if   command -v mise >/dev/null 2>&1; then log "tool-versions pin (mise active): $pin"
  elif command -v asdf >/dev/null 2>&1; then log "tool-versions pin (asdf active): $pin"
  else warn ".tool-versions present but no mise/asdf on PATH — using PATH \"$GO\" (pin is optional; a go.mod 'toolchain' directive, if set, still applies)"; fi
fi

[ "$rc" -eq 0 ] && log "toolchain OK" || die "toolchain incomplete (see warnings above)"
