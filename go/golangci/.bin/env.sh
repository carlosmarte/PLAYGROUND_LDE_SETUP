#!/usr/bin/env bash
# env.sh — the registry + network environment for golangci-lint (Go).
#
# Usage:
#   source ./.bin/env.sh     # export the variables into your current shell
#   ./.bin/env.sh            # just print the resolved values (exports nothing)
#
# golangci-lint pulls modules through the Go toolchain, so this sets the Go
# module env plus the linter's cache dir. Verbosity is a CLI flag (--verbose),
# exported here as the portable LDE_VERBOSE hint. Nothing secret is stored here.

# ---------- portable knobs (override before sourcing) ----------
: "${LDE_VERBOSE:=true}"                       # verbose tool output (CLI --verbose)
: "${LDE_REGISTRY_NAME:=goproxy}"              # logical registry name
: "${LDE_REGISTRY_URL:=https://proxy.golang.org,direct}"  # GOPROXY chain
: "${LDE_CA_CERT:=}"                           # path to a client/CA cert (optional)
: "${LDE_CA_BUNDLE:=}"                         # path to a CA bundle (optional)
: "${LDE_SSL_VERIFY:=true}"                    # verify TLS certificates
: "${LDE_RETRIES:=3}"                          # network retry count (portable hint)
: "${LDE_TIMEOUT:=60}"                         # network timeout (portable hint)
export LDE_VERBOSE LDE_REGISTRY_NAME LDE_REGISTRY_URL LDE_CA_CERT LDE_CA_BUNDLE \
       LDE_SSL_VERIFY LDE_RETRIES LDE_TIMEOUT

# ---------- map portable knobs -> Go + golangci-lint variables ----------
LDE_EXPORTED=()
_set(){ export "$1=$2"; LDE_EXPORTED+=("$1"); }

_set GOPROXY "$LDE_REGISTRY_URL"
[ "$LDE_VERBOSE" = true ] && _set GOFLAGS "-v"
if [ "$LDE_SSL_VERIFY" = true ]; then
  _set GOSUMDB sum.golang.org
else
  _set GOSUMDB off
  _set GOINSECURE "*"
fi
[ -n "$LDE_CA_CERT" ]   && _set SSL_CERT_FILE "$LDE_CA_CERT"
[ -n "$LDE_CA_BUNDLE" ] && _set SSL_CERT_FILE "$LDE_CA_BUNDLE"
_set GOLANGCI_LINT_CACHE "${GOLANGCI_LINT_CACHE:-$HOME/.cache/golangci-lint}"

# ---------- print when executed (not sourced) ----------
_lde_sourced=0
if [ -n "${ZSH_VERSION:-}" ]; then
  case "${ZSH_EVAL_CONTEXT:-}" in *:file*) _lde_sourced=1;; esac
elif [ "${BASH_SOURCE:-$0}" != "$0" ]; then
  _lde_sourced=1
fi
if [ "$_lde_sourced" -eq 0 ]; then
  printf '\033[1;34m==>\033[0m golangci-lint registry env — %s @ %s\n' "$LDE_REGISTRY_NAME" "$LDE_REGISTRY_URL"
  printf '  portable: verbose=%s ssl_verify=%s retries=%s timeout=%ss ca_cert=%s ca_bundle=%s\n' \
    "$LDE_VERBOSE" "$LDE_SSL_VERIFY" "$LDE_RETRIES" "$LDE_TIMEOUT" "${LDE_CA_CERT:-<none>}" "${LDE_CA_BUNDLE:-<none>}"
  printf '  native (go / golangci-lint):\n'
  for _v in "${LDE_EXPORTED[@]}"; do printf '    %s=%s\n' "$_v" "${!_v}"; done
  printf '\nrun "source ./.bin/env.sh" to export these into your current shell.\n'
fi
unset -f _set 2>/dev/null || true
unset _v _lde_sourced 2>/dev/null || true
