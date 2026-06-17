#!/usr/bin/env bash
# env.sh — the registry + network environment for cargo-make (Rust).
#
# Usage:
#   source ./.bin/env.sh     # export the variables into your current shell
#   ./.bin/env.sh            # just print the resolved values (exports nothing)
#
# cargo-make tasks call cargo, so this sets the Cargo network env. cargo-make's
# own log level is a CLI flag (--loglevel verbose), exported here as the portable
# LDE_VERBOSE hint. Nothing secret is stored here.

# ---------- portable knobs (override before sourcing) ----------
: "${LDE_VERBOSE:=true}"                       # verbose tool output (CLI --loglevel)
: "${LDE_REGISTRY_NAME:=crates-io}"            # logical registry name
: "${LDE_REGISTRY_URL:=sparse+https://index.crates.io/}"  # registry index URL
: "${LDE_CA_CERT:=}"                           # path to a client/CA cert (optional)
: "${LDE_CA_BUNDLE:=}"                         # path to a CA bundle (optional)
: "${LDE_SSL_VERIFY:=true}"                    # verify TLS certificates
: "${LDE_RETRIES:=3}"                          # network retry count
: "${LDE_TIMEOUT:=60}"                         # network timeout (seconds)
export LDE_VERBOSE LDE_REGISTRY_NAME LDE_REGISTRY_URL LDE_CA_CERT LDE_CA_BUNDLE \
       LDE_SSL_VERIFY LDE_RETRIES LDE_TIMEOUT

# ---------- map portable knobs -> Cargo-native variables ----------
LDE_EXPORTED=()
_set(){ export "$1=$2"; LDE_EXPORTED+=("$1"); }

_RNAME="$(printf '%s' "$LDE_REGISTRY_NAME" | tr '[:lower:]-' '[:upper:]_')"
_set "CARGO_REGISTRIES_${_RNAME}_INDEX" "$LDE_REGISTRY_URL"
_set CARGO_NET_RETRY "$LDE_RETRIES"
_set CARGO_HTTP_TIMEOUT "$LDE_TIMEOUT"          # seconds
if [ "$LDE_VERBOSE" = true ]; then _set CARGO_TERM_VERBOSE true; else _set CARGO_TERM_VERBOSE false; fi
if [ "$LDE_SSL_VERIFY" = true ]; then _set CARGO_HTTP_CHECK_REVOKE true; else _set CARGO_HTTP_CHECK_REVOKE false; fi
_set CARGO_NET_GIT_FETCH_WITH_CLI true
[ -n "$LDE_CA_CERT" ]   && _set CARGO_HTTP_CAINFO "$LDE_CA_CERT"
[ -n "$LDE_CA_BUNDLE" ] && _set CARGO_HTTP_CAINFO "$LDE_CA_BUNDLE"

# ---------- print when executed (not sourced) ----------
_lde_sourced=0
if [ -n "${ZSH_VERSION:-}" ]; then
  case "${ZSH_EVAL_CONTEXT:-}" in *:file*) _lde_sourced=1;; esac
elif [ "${BASH_SOURCE:-$0}" != "$0" ]; then
  _lde_sourced=1
fi
if [ "$_lde_sourced" -eq 0 ]; then
  printf '\033[1;34m==>\033[0m cargo-make registry env — %s @ %s\n' "$LDE_REGISTRY_NAME" "$LDE_REGISTRY_URL"
  printf '  portable: verbose=%s ssl_verify=%s retries=%s timeout=%ss ca_cert=%s ca_bundle=%s\n' \
    "$LDE_VERBOSE" "$LDE_SSL_VERIFY" "$LDE_RETRIES" "$LDE_TIMEOUT" "${LDE_CA_CERT:-<none>}" "${LDE_CA_BUNDLE:-<none>}"
  printf '  native (Cargo):\n'
  for _v in "${LDE_EXPORTED[@]}"; do printf '    %s=%s\n' "$_v" "${!_v}"; done
  printf '\nrun "source ./.bin/env.sh" to export these into your current shell.\n'
fi
unset -f _set 2>/dev/null || true
unset _v _lde_sourced _RNAME 2>/dev/null || true
