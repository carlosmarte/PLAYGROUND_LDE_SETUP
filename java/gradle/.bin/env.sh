#!/usr/bin/env bash
# env.sh — the registry + network environment for Gradle (JVM).
#
# Usage:
#   source ./.bin/env.sh     # export the variables into your current shell
#   ./.bin/env.sh            # just print the resolved values (exports nothing)
#
# Gradle's repositories live in build.gradle; ORG_GRADLE_PROJECT_registryUrl is
# exported so a `repositories { maven { url = registryUrl } }` block can read it.
# Network/TLS tuning goes through GRADLE_OPTS. Every value is overridable via LDE_*.
# Nothing secret is stored here — point LDE_CA_CERT / LDE_CA_BUNDLE at a truststore.

# ---------- portable knobs (override before sourcing) ----------
: "${LDE_VERBOSE:=true}"                       # verbose tool output (gradle --info)
: "${LDE_REGISTRY_NAME:=central}"              # logical registry name
: "${LDE_REGISTRY_URL:=https://repo.maven.apache.org/maven2}"  # repository URL
: "${LDE_CA_CERT:=}"                           # path to a truststore (optional)
: "${LDE_CA_BUNDLE:=}"                          # path to a truststore (optional)
: "${LDE_SSL_VERIFY:=true}"                    # verify TLS certificates
: "${LDE_RETRIES:=3}"                          # network retry count
: "${LDE_TIMEOUT:=60}"                         # network timeout (seconds)
export LDE_VERBOSE LDE_REGISTRY_NAME LDE_REGISTRY_URL LDE_CA_CERT LDE_CA_BUNDLE \
       LDE_SSL_VERIFY LDE_RETRIES LDE_TIMEOUT

# ---------- map portable knobs -> Gradle-native variables ----------
LDE_EXPORTED=()
_set(){ export "$1=$2"; LDE_EXPORTED+=("$1"); }

_set ORG_GRADLE_PROJECT_registryUrl "$LDE_REGISTRY_URL"   # read in build.gradle repositories{}
[ "$LDE_VERBOSE" = true ] && _set ORG_GRADLE_PROJECT_verbose true
_ms="$(( LDE_TIMEOUT * 1000 ))"
_opts="-Dorg.gradle.internal.http.connectionTimeout=$_ms -Dorg.gradle.internal.http.socketTimeout=$_ms"
_opts="$_opts -Dorg.gradle.internal.repository.max.retries=$LDE_RETRIES -Dorg.gradle.internal.repository.initial.backoff=500"
[ -n "$LDE_CA_CERT" ]   && _opts="$_opts -Djavax.net.ssl.trustStore=$LDE_CA_CERT"
[ -n "$LDE_CA_BUNDLE" ] && _opts="$_opts -Djavax.net.ssl.trustStore=$LDE_CA_BUNDLE"
_set GRADLE_OPTS "${GRADLE_OPTS:+$GRADLE_OPTS }$_opts"

# ---------- print when executed (not sourced) ----------
_lde_sourced=0
if [ -n "${ZSH_VERSION:-}" ]; then
  case "${ZSH_EVAL_CONTEXT:-}" in *:file*) _lde_sourced=1;; esac
elif [ "${BASH_SOURCE:-$0}" != "$0" ]; then
  _lde_sourced=1
fi
if [ "$_lde_sourced" -eq 0 ]; then
  printf '\033[1;34m==>\033[0m Gradle registry env — %s @ %s\n' "$LDE_REGISTRY_NAME" "$LDE_REGISTRY_URL"
  printf '  portable: verbose=%s ssl_verify=%s retries=%s timeout=%ss ca_cert=%s ca_bundle=%s\n' \
    "$LDE_VERBOSE" "$LDE_SSL_VERIFY" "$LDE_RETRIES" "$LDE_TIMEOUT" "${LDE_CA_CERT:-<none>}" "${LDE_CA_BUNDLE:-<none>}"
  printf '  native (Gradle):\n'
  for _v in "${LDE_EXPORTED[@]}"; do printf '    %s=%s\n' "$_v" "${!_v}"; done
  printf '\nrun "source ./.bin/env.sh" to export these into your current shell.\n'
fi
unset -f _set 2>/dev/null || true
unset _v _lde_sourced _opts _ms 2>/dev/null || true
