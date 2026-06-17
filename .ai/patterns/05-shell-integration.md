# Pattern 05 — Shell integration emitter

## Intent

Give developers the PATH fixes, aliases, and tab-completions for the toolchain **without
silently editing their shell config**. A `shellrc` verb *prints* the config block; the
developer decides whether and where to install it.

## Problem

Setup scripts that append to `~/.zshrc`/`~/.bashrc` are invasive and surprising: they mutate
a file the user owns, can duplicate blocks on re-run, are hard to undo, and may run for the
wrong shell. Conversely, leaving PATH/completions undocumented means tools "aren't found"
after install (`~/.local/bin`, `~/.cargo/bin` not on `PATH`).

## Solution — print, don't mutate

`shellrc` writes a self-contained block to **stdout**. The user redirects it themselves:

```sh
./.bin/shellrc.sh >> ~/.zshrc      # or: make shellrc >> ~/.zshrc
```

The block has three parts, each derived from the canonical shell-setup brief:

1. **PATH** — prepend the dirs the toolchain installs into
   (`~/.local/bin`, and `~/.cargo/bin` for Rust-based tools like `uv`).
2. **Aliases** — short productivity aliases for the most-used commands, including a
   one-liner `release` (`build && publish`).
3. **Completions** — eval the tool's completion generator for the detected shell.

```sh
# ===== <toolchain> dev setup (generated) =====
export PATH="$HOME/.local/bin:$PATH"
alias t="<tool> test"
alias release="<build> && <publish>"
command -v <tool> >/dev/null 2>&1 && eval "$(<tool> completion <shell>)"
# =============================================
```

## Key techniques

- **Shell detection, with a safe default.** Read `${SHELL##*/}`, accept only `zsh`/`bash`,
  else fall back to `zsh`. Allow an override arg (`shellrc bash`).
- **Guard the completion eval.** `command -v <tool> && eval …` so sourcing the block never
  errors if the tool isn't installed yet.
- **Idempotent by construction.** Because it only prints, re-running is harmless; the user
  controls dedup. (A fancier version can emit sentinel markers for managed updates.)
- **Self-marking block.** Wrap in `# ===== … =====` comments so a human can find/remove it.

## Generalizing across ecosystems

| Concern | Python/poetry | Python/uv | Node/pnpm | Rust |
|---------|---------------|-----------|-----------|------|
| PATH dir | `~/.local/bin` | `~/.local/bin`, `~/.cargo/bin` | (corepack on PATH) | `~/.cargo/bin` |
| completion cmd | `poetry completions $sh` | `uv generate-shell-completion $sh` | `pnpm completion $sh` | `rustup completions $sh` |
| env knobs | `POETRY_VIRTUALENVS_IN_PROJECT=true` | — | — | — |
| `release` alias | `poetry build && twine upload dist/*` | `uv build && uvx twine upload dist/*` | `pnpm publish` | `cargo publish` |

> Tool-specific environment knobs belong here too. Example: the reference `poetry` emitter
> exports `POETRY_VIRTUALENVS_IN_PROJECT=true` so the venv lands in `./.venv` (IDE-friendly).

## Anti-patterns

- ❌ Appending to rc files from `setup`.
- ❌ Hard-coding one shell.
- ❌ Emitting `eval "$(tool completion …)"` without a `command -v` guard (breaks new shells).
- ❌ Writing the user's home-absolute paths literally instead of `$HOME`.

## Reference

- `../../uv/.bin/shellrc.sh` — PATH (incl. `~/.cargo/bin`), aliases, dual completion.
- `../../poetry/.bin/shellrc.sh` — adds the `POETRY_VIRTUALENVS_IN_PROJECT` env knob.
- Each `Makefile` `shellrc` target — the 3.81-safe `printf` rendering of the same block
  ([04](04-portable-task-runner.md)).
