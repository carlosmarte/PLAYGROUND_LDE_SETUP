#!/usr/bin/env bash
# env.sh — the registry + network environment for Maven (JVM).
#
# Usage:
#   source ./.bin/env.sh     # export the variables into your current shell
#   ./.bin/env.sh            # just print the resolved values (exports nothing)
#
# Maven's remote repository is configured in settings.xml (<mirror>/<repository>);
# this exports LDE_MAVEN_MIRROR_URL for that file to reference, plus the wagon /
# TLS tuning via MAVEN_OPTS. Every value is overridable via the LDE_* knobs.
# Nothing secret is stored here — point LDE_CA_CERT / LDE_CA_BUNDLE at a JKS/PKCS12
# truststore; auth stays in settings.xml <servers>.

# ---------- portable knobs (override before sourcing) ----------
: "${LDE_VERBOSE:=true}"                       # verbose tool output (mvn -X)
: "${LDE_REGISTRY_NAME:=central}"              # logical registry name
: "${LDE_REGISTRY_URL:=https://repo.maven.apache.org/maven2}"  # repository URL
: "${LDE_CA_CERT:=}"                           # path to a truststore (optional)
: "${LDE_CA_BUNDLE:=}"                          # path to a truststore (optional)
: "${LDE_SSL_VERIFY:=true}"                    # verify TLS certificates
: "${LDE_RETRIES:=3}"                          # network retry count
: "${LDE_TIMEOUT:=60}"                         # network timeout (seconds)
export LDE_VERBOSE LDE_REGISTRY_NAME LDE_REGISTRY_URL LDE_CA_CERT LDE_CA_BUNDLE \
       LDE_SSL_VERIFY LDE_RETRIES LDE_TIMEOUT

# ---------- map portable knobs -> Maven-native variables ----------
LDE_EXPORTED=()
_set(){ export "$1=$2"; LDE_EXPORTED+=("$1"); }

_set LDE_MAVEN_MIRROR_URL "$LDE_REGISTRY_URL"   # reference in settings.xml <mirror><url>
_ms="$(( LDE_TIMEOUT * 1000 ))"
_opts="-Dmaven.wagon.http.retryHandler.count=$LDE_RETRIES"
_opts="$_opts -Dmaven.wagon.rto=$_ms -Dmaven.wagon.httpconnectionManager.ttlSeconds=$LDE_TIMEOUT -Dmaven.wagon.http.connectionTimeout=$_ms"
if [ "$LDE_SSL_VERIFY" != true ]; then
  _opts="$_opts -Dmaven.wagon.http.ssl.insecure=true -Dmaven.wagon.http.ssl.allowall=true -Dmaven.wagon.http.ssl.ignore.validity.dates=true"
fi
[ -n "$LDE_CA_CERT" ]   && _opts="$_opts -Djavax.net.ssl.trustStore=$LDE_CA_CERT"
[ -n "$LDE_CA_BUNDLE" ] && _opts="$_opts -Djavax.net.ssl.trustStore=$LDE_CA_BUNDLE"
_set MAVEN_OPTS "${MAVEN_OPTS:+$MAVEN_OPTS }$_opts"
[ "$LDE_VERBOSE" = true ] && _set MAVEN_ARGS "${MAVEN_ARGS:+$MAVEN_ARGS }-X"

# ---------- print when executed (not sourced) ----------
_lde_sourced=0
if [ -n "${ZSH_VERSION:-}" ]; then
  case "${ZSH_EVAL_CONTEXT:-}" in *:file*) _lde_sourced=1;; esac
elif [ "${BASH_SOURCE:-$0}" != "$0" ]; then
  _lde_sourced=1
fi
if [ "$_lde_sourced" -eq 0 ]; then
  printf '\033[1;34m==>\033[0m Maven registry env — %s @ %s\n' "$LDE_REGISTRY_NAME" "$LDE_REGISTRY_URL"
  printf '  portable: verbose=%s ssl_verify=%s retries=%s timeout=%ss ca_cert=%s ca_bundle=%s\n' \
    "$LDE_VERBOSE" "$LDE_SSL_VERIFY" "$LDE_RETRIES" "$LDE_TIMEOUT" "${LDE_CA_CERT:-<none>}" "${LDE_CA_BUNDLE:-<none>}"
  printf '  native (Maven):\n'
  for _v in "${LDE_EXPORTED[@]}"; do printf '    %s=%s\n' "$_v" "${!_v}"; done
  printf '\nrun "source ./.bin/env.sh" to export these into your current shell.\n'
fi
unset -f _set 2>/dev/null || true
unset _v _lde_sourced _opts _ms 2>/dev/null || true
