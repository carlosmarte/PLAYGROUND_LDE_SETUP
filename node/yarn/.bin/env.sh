#!/usr/bin/env bash
# env.sh — the registry + network environment for Yarn (Node.js).
#
# Usage:
#   source ./.bin/env.sh     # export the variables into your current shell
#   ./.bin/env.sh            # just print the resolved values (exports nothing)
#
# Covers both Yarn Berry (YARN_*) and Yarn Classic (YARN_REGISTRY / NPM_CONFIG_*).
# Every value is overridable: set the matching LDE_* knob before sourcing.
# Nothing secret is stored here — point LDE_CA_CERT / LDE_CA_BUNDLE at your own files.

# ---------- portable knobs (override before sourcing) ----------
: "${LDE_VERBOSE:=true}"                       # verbose tool output
: "${LDE_REGISTRY_NAME:=npmjs}"                # logical registry name
: "${LDE_REGISTRY_URL:=https://registry.npmjs.org/}"  # registry / index URL
: "${LDE_CA_CERT:=}"                           # path to a client/CA cert (optional)
: "${LDE_CA_BUNDLE:=}"                         # path to a CA bundle (optional)
: "${LDE_SSL_VERIFY:=true}"                    # verify TLS certificates
: "${LDE_RETRIES:=3}"                          # network retry count
: "${LDE_TIMEOUT:=60}"                         # network timeout (seconds)
export LDE_VERBOSE LDE_REGISTRY_NAME LDE_REGISTRY_URL LDE_CA_CERT LDE_CA_BUNDLE \
       LDE_SSL_VERIFY LDE_RETRIES LDE_TIMEOUT

# ---------- map portable knobs -> Yarn-native variables ----------
LDE_EXPORTED=()
_set(){ export "$1=$2"; LDE_EXPORTED+=("$1"); }

_set YARN_NPM_REGISTRY_SERVER "$LDE_REGISTRY_URL"            # Yarn Berry
_set YARN_REGISTRY            "$LDE_REGISTRY_URL"            # Yarn Classic (v1)
if [ "$LDE_VERBOSE" = true ]; then _set NPM_CONFIG_LOGLEVEL verbose; else _set NPM_CONFIG_LOGLEVEL notice; fi
_set YARN_HTTP_TIMEOUT    "$(( LDE_TIMEOUT * 1000 ))"        # Berry, milliseconds
_set YARN_NETWORK_TIMEOUT "$(( LDE_TIMEOUT * 1000 ))"        # Classic --network-timeout
_set YARN_HTTP_RETRY      "$LDE_RETRIES"
if [ "$LDE_SSL_VERIFY" = true ]; then _set YARN_ENABLE_STRICT_SSL true; else _set YARN_ENABLE_STRICT_SSL false; fi
[ -n "$LDE_CA_CERT" ]   && _set YARN_HTTPS_CA_FILE_PATH "$LDE_CA_CERT"
[ -n "$LDE_CA_BUNDLE" ] && _set NODE_EXTRA_CA_CERTS     "$LDE_CA_BUNDLE"

# ---------- print when executed (not sourced) ----------
_lde_sourced=0
if [ -n "${ZSH_VERSION:-}" ]; then
  case "${ZSH_EVAL_CONTEXT:-}" in *:file*) _lde_sourced=1;; esac
elif [ "${BASH_SOURCE:-$0}" != "$0" ]; then
  _lde_sourced=1
fi
if [ "$_lde_sourced" -eq 0 ]; then
  printf '\033[1;34m==>\033[0m Yarn registry env — %s @ %s\n' "$LDE_REGISTRY_NAME" "$LDE_REGISTRY_URL"
  printf '  portable: verbose=%s ssl_verify=%s retries=%s timeout=%ss ca_cert=%s ca_bundle=%s\n' \
    "$LDE_VERBOSE" "$LDE_SSL_VERIFY" "$LDE_RETRIES" "$LDE_TIMEOUT" "${LDE_CA_CERT:-<none>}" "${LDE_CA_BUNDLE:-<none>}"
  printf '  native (Yarn):\n'
  for _v in "${LDE_EXPORTED[@]}"; do printf '    %s=%s\n' "$_v" "${!_v}"; done
  printf '\nrun "source ./.bin/env.sh" to export these into your current shell.\n'
fi
unset -f _set 2>/dev/null || true
unset _v _lde_sourced 2>/dev/null || true
