#!/usr/bin/env bash
# publish — crates.io release. Non-destructive locally: runs `cargo publish --dry-run`
# (packages + verifies, never uploads) then prints the real release procedure.
# No secrets in the repo: a real publish authenticates via crates.io Trusted Publishing
# (OIDC in CI) or a CARGO_REGISTRY_TOKEN read from the environment — never committed.
# Standalone: self-contained.   ./.bin/publish.sh [version]   (default: 0.1.0)
set -euo pipefail
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
CARGO="${CARGO:-cargo}"
ver="${1:-0.1.0}"

log "integrity check: cargo publish --dry-run"
"$CARGO" publish --dry-run --allow-dirty || warn "dry-run reported issues (see above)"

log "crates.io release procedure (no upload performed):"
printf '%s\n' "  1. bump version in Cargo.toml to $ver, commit, then: git tag v$ver && git push origin v$ver"
printf '%s\n' "  2. CI publishes on the tag via Trusted Publishing (OIDC, no stored token)"
printf '%s\n' "  3. manual fallback:  CARGO_REGISTRY_TOKEN=... cargo publish   (token from env, never the repo)"
printf '%s\n' "  consumers pull it:   cargo add demo@$ver"
