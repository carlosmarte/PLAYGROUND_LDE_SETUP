#!/usr/bin/env bash
# publish — Go has no package registry: a module is "published" by tagging a version
# in VCS; the module proxy (proxy.golang.org) indexes the tag on first fetch.
# Standalone: self-contained. Non-destructive — prints the release procedure only.
# No secrets live in this repo; a real release pushes a tag with your own git creds.
#   ./.bin/publish.sh [version]   (default: v0.1.0)
set -euo pipefail
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
ver="${1:-v0.1.0}"

log "Go module release model (no registry upload):"
printf '%s\n' "  1. tag the version:    git tag $ver && git push origin $ver"
printf '%s\n' "  2. proxy indexes it:   proxy.golang.org fetches the tag on first 'go get'"
printf '%s\n' "  3. consumers pull it:  go get example.com/demo@$ver"
printf '%s\n' "  binaries (optional):   tag a release, let goreleaser build/upload to GitHub Releases"
command -v goreleaser >/dev/null 2>&1 \
  || warn "goreleaser not installed (only needed for binary releases): go install github.com/goreleaser/goreleaser@latest"
