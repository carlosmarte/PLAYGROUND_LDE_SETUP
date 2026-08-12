#!/usr/bin/env bash
# matrix — run the suite against every Python in [[tool.hatch.envs.hatch-test.matrix]].
# Standalone: self-contained. Extra args are forwarded to pytest.
#   ./.bin/matrix.sh            -> hatch test --all
#   ./.bin/matrix.sh 3.11       -> just that interpreter (hatch test -py 3.11)
# Interpreters Hatch cannot find can be fetched with: hatch python install all
set -euo pipefail
log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"
HATCH="${HATCH:-hatch}"

case "${1:-}" in
  [0-9]*) py="$1"; shift; log "hatch test -py $py"; exec "$HATCH" test -py "$py" "$@";;
esac

log "hatch test --all"
"$HATCH" test --all "$@"
