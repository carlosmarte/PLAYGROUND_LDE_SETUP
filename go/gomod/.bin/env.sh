#!/usr/bin/env bash
# env.sh — the registry + network environment for Go modules (go).
#
# Usage:
#   source ./.bin/env.sh     # export the variables into your current shell
#   ./.bin/env.sh            # just print the resolved values (exports nothing)
#
# Every value is overridable: set the matching LDE_* knob before sourcing.
# Note: the Go toolchain has no native HTTP retry/timeout env (those live in the
# git/HTTP layer) — LDE_RETRIES / LDE_TIMEOUT are exported as portable hints.
# Nothing secret is stored here — point LDE_CA_CERT / LDE_CA_BUNDLE at your own files.

# ---------- portable knobs (override before sourcing) ----------
: "${LDE_VERBOSE:=true}"                       # verbose tool output
: "${LDE_REGISTRY_NAME:=goproxy}"              # logical registry name
: "${LDE_REGISTRY_URL:=https://proxy.golang.org,direct}"  # GOPROXY chain
: "${LDE_CA_CERT:=}"                           # path to a client/CA cert (optional)
: "${LDE_CA_BUNDLE:=}"                         # path to a CA bundle (optional)
: "${LDE_SSL_VERIFY:=true}"                    # verify TLS certificates
: "${LDE_RETRIES:=3}"                          # network retry count (portable hint)
: "${LDE_TIMEOUT:=60}"                         # network timeout (portable hint)
export LDE_VERBOSE LDE_REGISTRY_NAME LDE_REGISTRY_URL LDE_CA_CERT LDE_CA_BUNDLE \
       LDE_SSL_VERIFY LDE_RETRIES LDE_TIMEOUT

# ---------- map portable knobs -> Go-native variables ----------
LDE_EXPORTED=()
_set(){ export "$1=$2"; LDE_EXPORTED+=("$1"); }

_set GOPROXY "$LDE_REGISTRY_URL"
[ "$LDE_VERBOSE" = true ] && _set GOFLAGS "-v"
if [ "$LDE_SSL_VERIFY" = true ]; then
  _set GOSUMDB sum.golang.org
else
  _set GOSUMDB off
  _set GOINSECURE "*"
  _set GOFLAGS "${GOFLAGS:+$GOFLAGS }-insecure"
fi
[ -n "$LDE_CA_CERT" ]   && _set SSL_CERT_FILE "$LDE_CA_CERT"
[ -n "$LDE_CA_BUNDLE" ] && _set SSL_CERT_FILE "$LDE_CA_BUNDLE"

# ---------- print when executed (not sourced) ----------
_lde_sourced=0
if [ -n "${ZSH_VERSION:-}" ]; then
  case "${ZSH_EVAL_CONTEXT:-}" in *:file*) _lde_sourced=1;; esac
elif [ "${BASH_SOURCE:-$0}" != "$0" ]; then
  _lde_sourced=1
fi
if [ "$_lde_sourced" -eq 0 ]; then
  printf '\033[1;34m==>\033[0m Go modules registry env — %s @ %s\n' "$LDE_REGISTRY_NAME" "$LDE_REGISTRY_URL"
  printf '  portable: verbose=%s ssl_verify=%s retries=%s timeout=%ss ca_cert=%s ca_bundle=%s\n' \
    "$LDE_VERBOSE" "$LDE_SSL_VERIFY" "$LDE_RETRIES" "$LDE_TIMEOUT" "${LDE_CA_CERT:-<none>}" "${LDE_CA_BUNDLE:-<none>}"
  printf '  native (go):\n'
  for _v in "${LDE_EXPORTED[@]}"; do printf '    %s=%s\n' "$_v" "${!_v}"; done
  printf '\nrun "source ./.bin/env.sh" to export these into your current shell.\n'
fi
unset -f _set 2>/dev/null || true
unset _v _lde_sourced 2>/dev/null || true
