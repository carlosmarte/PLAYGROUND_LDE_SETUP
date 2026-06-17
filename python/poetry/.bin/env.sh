#!/usr/bin/env bash
# env.sh — the registry + network environment for Poetry (Python).
#
# Usage:
#   source ./.bin/env.sh     # export the variables into your current shell
#   ./.bin/env.sh            # just print the resolved values (exports nothing)
#
# Poetry names a repository, so LDE_REGISTRY_NAME becomes the segment in
# POETRY_REPOSITORIES_<NAME>_URL. Verbosity is a CLI flag (-vvv), exported here
# as the portable LDE_VERBOSE hint. Nothing secret is stored here — point
# LDE_CA_CERT / LDE_CA_BUNDLE at your own files.

# ---------- portable knobs (override before sourcing) ----------
: "${LDE_VERBOSE:=true}"                       # verbose tool output (CLI -vvv)
: "${LDE_REGISTRY_NAME:=pypi}"                 # logical registry / repository name
: "${LDE_REGISTRY_URL:=https://pypi.org/simple/}"  # repository URL
: "${LDE_CA_CERT:=}"                           # path to a client/CA cert (optional)
: "${LDE_CA_BUNDLE:=}"                         # path to a CA bundle (optional)
: "${LDE_SSL_VERIFY:=true}"                    # verify TLS certificates
: "${LDE_RETRIES:=3}"                          # network retry count (portable hint)
: "${LDE_TIMEOUT:=60}"                         # network timeout (seconds)
export LDE_VERBOSE LDE_REGISTRY_NAME LDE_REGISTRY_URL LDE_CA_CERT LDE_CA_BUNDLE \
       LDE_SSL_VERIFY LDE_RETRIES LDE_TIMEOUT

# ---------- map portable knobs -> Poetry-native variables ----------
LDE_EXPORTED=()
_set(){ export "$1=$2"; LDE_EXPORTED+=("$1"); }

_RNAME="$(printf '%s' "$LDE_REGISTRY_NAME" | tr '[:lower:]-' '[:upper:]_')"
_set "POETRY_REPOSITORIES_${_RNAME}_URL" "$LDE_REGISTRY_URL"
_set POETRY_REQUESTS_TIMEOUT "$LDE_TIMEOUT"
_set POETRY_INSTALLER_MAX_WORKERS 4
_set POETRY_VIRTUALENVS_IN_PROJECT true
if [ -n "$LDE_CA_CERT" ]; then
  _set REQUESTS_CA_BUNDLE "$LDE_CA_CERT"
fi
if [ -n "$LDE_CA_BUNDLE" ]; then
  _set REQUESTS_CA_BUNDLE "$LDE_CA_BUNDLE"
  _set SSL_CERT_FILE      "$LDE_CA_BUNDLE"
  _set CURL_CA_BUNDLE     "$LDE_CA_BUNDLE"
fi

# ---------- print when executed (not sourced) ----------
_lde_sourced=0
if [ -n "${ZSH_VERSION:-}" ]; then
  case "${ZSH_EVAL_CONTEXT:-}" in *:file*) _lde_sourced=1;; esac
elif [ "${BASH_SOURCE:-$0}" != "$0" ]; then
  _lde_sourced=1
fi
if [ "$_lde_sourced" -eq 0 ]; then
  printf '\033[1;34m==>\033[0m Poetry registry env — %s @ %s\n' "$LDE_REGISTRY_NAME" "$LDE_REGISTRY_URL"
  printf '  portable: verbose=%s ssl_verify=%s retries=%s timeout=%ss ca_cert=%s ca_bundle=%s\n' \
    "$LDE_VERBOSE" "$LDE_SSL_VERIFY" "$LDE_RETRIES" "$LDE_TIMEOUT" "${LDE_CA_CERT:-<none>}" "${LDE_CA_BUNDLE:-<none>}"
  printf '  native (Poetry):\n'
  for _v in "${LDE_EXPORTED[@]}"; do printf '    %s=%s\n' "$_v" "${!_v}"; done
  printf '\nrun "source ./.bin/env.sh" to export these into your current shell.\n'
fi
unset -f _set 2>/dev/null || true
unset _v _lde_sourced _RNAME 2>/dev/null || true
