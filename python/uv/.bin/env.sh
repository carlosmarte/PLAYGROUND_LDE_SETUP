#!/usr/bin/env bash
# env.sh — the registry + network environment for uv (Python).
#
# Usage:
#   source ./.bin/env.sh     # export the variables into your current shell
#   ./.bin/env.sh            # just print the resolved values (exports nothing)
#
# Every value is overridable: set the matching LDE_* knob before sourcing.
# Note: uv has no native per-request retry knob — LDE_RETRIES is exported as a
# portable hint only. Nothing secret is stored here — point LDE_CA_CERT /
# LDE_CA_BUNDLE at your own files.

# ---------- portable knobs (override before sourcing) ----------
: "${LDE_VERBOSE:=true}"                       # verbose tool output
: "${LDE_REGISTRY_NAME:=pypi}"                 # logical registry name
: "${LDE_REGISTRY_URL:=https://pypi.org/simple/}"  # index URL
: "${LDE_CA_CERT:=}"                           # path to a client/CA cert (optional)
: "${LDE_CA_BUNDLE:=}"                         # path to a CA bundle (optional)
: "${LDE_SSL_VERIFY:=true}"                    # verify TLS certificates
: "${LDE_RETRIES:=3}"                          # network retry count (portable hint)
: "${LDE_TIMEOUT:=60}"                         # network timeout (seconds)
export LDE_VERBOSE LDE_REGISTRY_NAME LDE_REGISTRY_URL LDE_CA_CERT LDE_CA_BUNDLE \
       LDE_SSL_VERIFY LDE_RETRIES LDE_TIMEOUT

# ---------- map portable knobs -> uv-native variables ----------
LDE_EXPORTED=()
_set(){ export "$1=$2"; LDE_EXPORTED+=("$1"); }

_set UV_DEFAULT_INDEX "$LDE_REGISTRY_URL"       # current uv
_set UV_INDEX_URL     "$LDE_REGISTRY_URL"       # older uv name (still honored)
_set UV_HTTP_TIMEOUT "$LDE_TIMEOUT"             # seconds
_set UV_CONCURRENT_DOWNLOADS 8
if [ "$LDE_VERBOSE" = true ]; then _set UV_NO_PROGRESS 0; else _set UV_NO_PROGRESS 1; fi
if [ "$LDE_SSL_VERIFY" != true ]; then
  _host="${LDE_REGISTRY_URL#*://}"; _host="${_host%%/*}"
  _set UV_INSECURE_HOST "$_host"
fi
if [ -n "$LDE_CA_CERT" ] || [ -n "$LDE_CA_BUNDLE" ]; then _set UV_NATIVE_TLS true; fi
[ -n "$LDE_CA_CERT" ]   && _set SSL_CERT_FILE "$LDE_CA_CERT"
if [ -n "$LDE_CA_BUNDLE" ]; then
  _set SSL_CERT_FILE      "$LDE_CA_BUNDLE"
  _set REQUESTS_CA_BUNDLE "$LDE_CA_BUNDLE"
fi

# ---------- print when executed (not sourced) ----------
_lde_sourced=0
if [ -n "${ZSH_VERSION:-}" ]; then
  case "${ZSH_EVAL_CONTEXT:-}" in *:file*) _lde_sourced=1;; esac
elif [ "${BASH_SOURCE:-$0}" != "$0" ]; then
  _lde_sourced=1
fi
if [ "$_lde_sourced" -eq 0 ]; then
  printf '\033[1;34m==>\033[0m uv registry env — %s @ %s\n' "$LDE_REGISTRY_NAME" "$LDE_REGISTRY_URL"
  printf '  portable: verbose=%s ssl_verify=%s retries=%s timeout=%ss ca_cert=%s ca_bundle=%s\n' \
    "$LDE_VERBOSE" "$LDE_SSL_VERIFY" "$LDE_RETRIES" "$LDE_TIMEOUT" "${LDE_CA_CERT:-<none>}" "${LDE_CA_BUNDLE:-<none>}"
  printf '  native (uv):\n'
  for _v in "${LDE_EXPORTED[@]}"; do printf '    %s=%s\n' "$_v" "${!_v}"; done
  printf '\nrun "source ./.bin/env.sh" to export these into your current shell.\n'
fi
unset -f _set 2>/dev/null || true
unset _v _lde_sourced _host 2>/dev/null || true
