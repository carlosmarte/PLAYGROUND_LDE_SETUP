#!/usr/bin/env bash
# env.sh — the registry + network environment for sbt (Scala/JVM).
#
# Usage:
#   source ./.bin/env.sh     # export the variables into your current shell
#   ./.bin/env.sh            # just print the resolved values (exports nothing)
#
# sbt resolves through Coursier; COURSIER_REPOSITORIES sets the resolver list and
# SBT_OPTS carries the JVM/TLS tuning. Every value is overridable via LDE_*.
# Nothing secret is stored here — point LDE_CA_CERT / LDE_CA_BUNDLE at a truststore.

# ---------- portable knobs (override before sourcing) ----------
: "${LDE_VERBOSE:=true}"                       # verbose tool output (sbt -v)
: "${LDE_REGISTRY_NAME:=central}"              # logical registry name
: "${LDE_REGISTRY_URL:=https://repo.maven.apache.org/maven2}"  # repository URL
: "${LDE_CA_CERT:=}"                           # path to a truststore (optional)
: "${LDE_CA_BUNDLE:=}"                          # path to a truststore (optional)
: "${LDE_SSL_VERIFY:=true}"                    # verify TLS certificates
: "${LDE_RETRIES:=3}"                          # network retry count (portable hint)
: "${LDE_TIMEOUT:=60}"                         # network timeout (seconds)
export LDE_VERBOSE LDE_REGISTRY_NAME LDE_REGISTRY_URL LDE_CA_CERT LDE_CA_BUNDLE \
       LDE_SSL_VERIFY LDE_RETRIES LDE_TIMEOUT

# ---------- map portable knobs -> sbt-native variables ----------
LDE_EXPORTED=()
_set(){ export "$1=$2"; LDE_EXPORTED+=("$1"); }

_set COURSIER_REPOSITORIES "central|$LDE_REGISTRY_URL"    # coursier resolver chain
_opts="-Dsbt.override.build.repos=true -Dsbt.coursier.home=${COURSIER_CACHE:-$HOME/.cache/coursier}"
[ -n "$LDE_CA_CERT" ]   && _opts="$_opts -Djavax.net.ssl.trustStore=$LDE_CA_CERT"
[ -n "$LDE_CA_BUNDLE" ] && _opts="$_opts -Djavax.net.ssl.trustStore=$LDE_CA_BUNDLE"
_set SBT_OPTS "${SBT_OPTS:+$SBT_OPTS }$_opts"

# ---------- print when executed (not sourced) ----------
_lde_sourced=0
if [ -n "${ZSH_VERSION:-}" ]; then
  case "${ZSH_EVAL_CONTEXT:-}" in *:file*) _lde_sourced=1;; esac
elif [ "${BASH_SOURCE:-$0}" != "$0" ]; then
  _lde_sourced=1
fi
if [ "$_lde_sourced" -eq 0 ]; then
  printf '\033[1;34m==>\033[0m sbt registry env — %s @ %s\n' "$LDE_REGISTRY_NAME" "$LDE_REGISTRY_URL"
  printf '  portable: verbose=%s ssl_verify=%s retries=%s timeout=%ss ca_cert=%s ca_bundle=%s\n' \
    "$LDE_VERBOSE" "$LDE_SSL_VERIFY" "$LDE_RETRIES" "$LDE_TIMEOUT" "${LDE_CA_CERT:-<none>}" "${LDE_CA_BUNDLE:-<none>}"
  printf '  native (sbt / coursier):\n'
  for _v in "${LDE_EXPORTED[@]}"; do printf '    %s=%s\n' "$_v" "${!_v}"; done
  printf '\nrun "source ./.bin/env.sh" to export these into your current shell.\n'
fi
unset -f _set 2>/dev/null || true
unset _v _lde_sourced _opts 2>/dev/null || true
