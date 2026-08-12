# Pattern 03 — Self-contained script

## Intent

Each verb script is runnable in complete isolation: it sets its own safety flags, defines
its own helpers, locates its own project root, and discovers its own tools. No shared
"lib" to source, no required working directory, no assumed environment.

## Problem

Scripts that `source ./lib/common.sh`, assume the caller `cd`'d into the project, or read
undocumented env vars are fragile: they break when invoked by an absolute path, from a hook,
from CI, or after a sibling file is moved. They also violate the standalone contract
([01](01-dual-standalone-interfaces.md)) by introducing a hidden dependency edge.

## Solution — the anatomy

Every script follows the same skeleton (shown in Bash; the *structure* ports to PowerShell,
Node, Python, etc.):

```bash
#!/usr/bin/env bash
# <verb> — <one-line description>.
# Standalone: depends only on <shell> + <toolchain>. No other repo files required.
set -euo pipefail                       # (1) strict mode

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }     # (2) inline helpers
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$ROOT"   # (3) self-locate

TOOL="${TOOL:-<default-tool>}"          # (4) env-overridable tool name

command -v "$TOOL" >/dev/null 2>&1 || die "<tool> not found — install: <hint>"  # (5) guard

log "<doing the thing>"                 # (6) the actual work
"$TOOL" <args> "$@"                      # (7) forward extra args where it makes sense
```

### The seven elements

1. **Strict mode.** Fail fast on errors, unset vars, and broken pipes. (`set -euo
   pipefail` in Bash; `Set-StrictMode -Version Latest; $ErrorActionPreference='Stop'` in
   PowerShell; `set -e` equivalent in your runtime.)
2. **Inline helpers.** `log`/`warn`/`die` defined in the file — not sourced. Keeps the
   file standalone and the output consistent.
3. **Self-location.** Resolve the script's own directory and `cd` to the project root from
   there, so the script works regardless of the caller's CWD or whether it's invoked by
   relative or absolute path.
4. **Env-overridable tool name.** `TOOL="${TOOL:-poetry}"` lets callers swap binaries
   (`POETRY=poetry2 ./.bin/test.sh`, pinned paths in CI) without editing the script.
5. **Explicit guard.** Check the tool exists and **print the install hint** on failure.
   This is the per-script echo of the `doctor` verb.
6. **Loud steps.** `log` before each meaningful action so failures are locatable.
7. **Arg forwarding.** Pass `"$@"` to the underlying tool for verbs like `test`/`run`.

## Idempotency & safety

- **`setup`/`install` must be re-runnable** with no ill effect (guard env creation with
  `[ -d .venv ] || create`, use `--force`/`--sync` where the tool supports it).
- **Destructive verbs are scoped.** `clean` removes only known artifact/cache paths and
  **never** the dependency env unless that's its explicit job (the reference `pip`/`pipx`
  `clean` keeps the venv / installed apps and says so).
- **No secrets.** `publish` reads creds from env / keychain / `~/.pypirc`-equivalent; the
  script contains none. State this in the header comment.

## Portability notes

- Prefer `#!/usr/bin/env bash` over `#!/bin/bash` (macOS bash is old and not at `/bin` for
  v4+).
- Use arrays for conditional flag lists (`ARGS=(--repository testpypi)`) to avoid quoting
  bugs.
- Keep `chmod +x` on every script and commit the bit.

## Cross-runtime equivalents

| Element | Bash | PowerShell | Node (`.mjs`) |
|---------|------|------------|---------------|
| strict mode | `set -euo pipefail` | `Set-StrictMode; $ErrorActionPreference='Stop'` | `process.on('unhandledRejection', e=>{throw e})` |
| self-locate | `dirname "${BASH_SOURCE[0]}"` | `$PSScriptRoot` | `fileURLToPath(import.meta.url)` |
| tool override | `${TOOL:-x}` | `$env:TOOL ?? 'x'` | `process.env.TOOL ?? 'x'` |
| guard | `command -v` | `Get-Command -EA SilentlyContinue` | `which`/`execFileSync` probe |

## Reference

- `../../poetry/.bin/setup.sh` — install-if-missing + idempotent config + install.
- `../../uv/.bin/test.sh` — minimal verb with `"$@"` forwarding.
- `../../pipx/.bin/publish.sh` — array-based conditional flags + "no secrets" header.
- `../../pip/.bin/lint.sh` — `tool()` resolver preferring the local venv binary.
