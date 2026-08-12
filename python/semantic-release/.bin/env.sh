#!/usr/bin/env bash
# env.sh — the registry + network environment for python-semantic-release (Python).
#
# Usage:
#   source ./.bin/env.sh     # export the variables into your current shell
#   ./.bin/env.sh            # just print the resolved values (exports nothing)
#
# A release touches three endpoints: the index it installs from (PIP_*), the index it
# uploads to (TWINE_*), and the VCS it tags/releases on (GH_TOKEN — never set here).
# Every value is overridable: set the matching LDE_* knob before sourcing.
# Nothing secret is stored here — export GH_TOKEN and TWINE_PASSWORD from your keychain.

# ---------- portable knobs (override before sourcing) ----------
: "${LDE_VERBOSE:=true}"                       # verbose tool output
: "${LDE_REGISTRY_NAME:=pypi}"                 # logical registry name
: "${LDE_REGISTRY_URL:=https://pypi.org/simple/}"       # index URL (install side)
: "${LDE_PUBLISH_URL:=https://upload.pypi.org/legacy/}" # upload URL (publish side)
: "${LDE_CA_CERT:=}"                           # path to a client/CA cert (optional)
: "${LDE_CA_BUNDLE:=}"                         # path to a CA bundle (optional)
: "${LDE_SSL_VERIFY:=true}"                    # verify TLS certificates
: "${LDE_RETRIES:=3}"                          # network retry count
: "${LDE_TIMEOUT:=60}"                         # network timeout (seconds)
: "${LDE_RELEASE_AUTHOR:=semantic-release <semantic-release>}"  # commit author for releases
export LDE_VERBOSE LDE_REGISTRY_NAME LDE_REGISTRY_URL LDE_PUBLISH_URL LDE_CA_CERT \
       LDE_CA_BUNDLE LDE_SSL_VERIFY LDE_RETRIES LDE_TIMEOUT LDE_RELEASE_AUTHOR

# ---------- map portable knobs -> release-toolchain variables ----------
LDE_EXPORTED=()
_set(){ export "$1=$2"; LDE_EXPORTED+=("$1"); }

_set GIT_COMMIT_AUTHOR "$LDE_RELEASE_AUTHOR"    # [tool.semantic_release.commit_author].env
_set PIP_INDEX_URL "$LDE_REGISTRY_URL"          # build_command resolves through pip
_set PIP_RETRIES "$LDE_RETRIES"
_set PIP_TIMEOUT "$LDE_TIMEOUT"
_set PIP_DISABLE_PIP_VERSION_CHECK 1
_set TWINE_REPOSITORY_URL "$LDE_PUBLISH_URL"
_set TWINE_NON_INTERACTIVE 1
[ "$LDE_VERBOSE" = true ] && _set PIP_VERBOSE 1
if [ "$LDE_SSL_VERIFY" != true ]; then
  _host="${LDE_REGISTRY_URL#*://}"; _host="${_host%%/*}"
  _set PIP_TRUSTED_HOST "$_host"
fi
[ -n "$LDE_CA_CERT" ] && { _set PIP_CERT "$LDE_CA_CERT"; _set TWINE_CERT "$LDE_CA_CERT"; }
if [ -n "$LDE_CA_BUNDLE" ]; then
  _set TWINE_CERT         "$LDE_CA_BUNDLE"
  _set REQUESTS_CA_BUNDLE "$LDE_CA_BUNDLE"
  _set SSL_CERT_FILE      "$LDE_CA_BUNDLE"
  _set GIT_SSL_CAINFO     "$LDE_CA_BUNDLE"      # git push over HTTPS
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
  printf '\033[1;34m==>\033[0m semantic-release env — %s (index %s -> upload %s)\n' \
    "$LDE_REGISTRY_NAME" "$LDE_REGISTRY_URL" "$LDE_PUBLISH_URL"
  printf '  portable: verbose=%s ssl_verify=%s retries=%s timeout=%ss ca_cert=%s ca_bundle=%s\n' \
    "$LDE_VERBOSE" "$LDE_SSL_VERIFY" "$LDE_RETRIES" "$LDE_TIMEOUT" "${LDE_CA_CERT:-<none>}" "${LDE_CA_BUNDLE:-<none>}"
  printf '  native (git/pip/twine):\n'
  for _v in "${LDE_EXPORTED[@]}"; do printf '    %s=%s\n' "$_v" "${!_v}"; done
  printf '  vcs token: %s (export it yourself; never stored here)\n' \
    "${GH_TOKEN:+GH_TOKEN=<set>}${GH_TOKEN:-${GITHUB_TOKEN:+GITHUB_TOKEN=<set>}}${GH_TOKEN:-${GITHUB_TOKEN:-<none>}}"
  printf '\nrun "source ./.bin/env.sh" to export these into your current shell.\n'
fi
unset -f _set 2>/dev/null || true
unset _v _lde_sourced _host 2>/dev/null || true
