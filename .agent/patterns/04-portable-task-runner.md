# Pattern 04 — Portable task runner

## Intent

A task runner (Makefile in the reference impl) that is **self-documenting**, **dependency-
free**, and **portable to the oldest runner you must support** — so `make help` works for
every contributor on a fresh machine with no extra installs.

## Problem

Task runners commonly (a) have no discoverable list of targets, (b) require a newer runner
than what ships on the OS, and (c) rely on multi-line shell state that silently breaks on
older versions. On macOS the default is **GNU Make 3.81 (2006)**, which lacks `.ONESHELL`
and `.SHELLFLAGS` — features many modern Makefiles assume. Recipes that use heredocs or
multi-line `if/fi` blocks break with confusing errors there.

## Solution

### 1. Self-documenting `help` (the default goal)

Annotate targets with `## description` and generate help by scraping the file:

```make
.DEFAULT_GOAL := help
help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'
```

This needs no plugin and stays correct as targets are added — the docs live on the targets.

### 2. Target the oldest runner (3.81-safe recipes)

Do **not** rely on `.ONESHELL`. Without it, each recipe *line* runs in its own shell, so:

- **No heredocs across lines.** Emit multi-line output with repeated `@printf '%s\n' '...'`
  lines instead (each line is its own command — safe everywhere).
- **No multi-line `if/fi`.** Collapse to a single logical line with `;`/`&&`, or use
  backslash continuation (Make joins `\`-continued lines into one before invoking the shell).
- **Independent lines are fine.** Sequential, non-shared-state commands each on their own
  line work — and Make stops on the first failure, which is what you want.

```make
# ❌ needs .ONESHELL (breaks on Make 3.81)
install:
	if [ -f lock ]; then
	  sync lock
	fi

# ✅ portable: single logical line
install:
	@if [ -f lock ]; then sync lock; else install-deps; fi
```

### 3. Env-overridable tool variables

Mirror the script pattern ([03](03-self-contained-script.md)) with `?=` so callers/CI can
swap binaries: `POETRY ?= poetry`, then use `$(POETRY)`.

### 4. Argument forwarding

Expose an `ARGS` variable for pass-through verbs: `test: ; $(TOOL) test $(ARGS)` →
`make test ARGS="-k smoke"`. This is the runner-side equivalent of the script's `"$@"`.

### 5. Dependency edges encode invariants

`build: clean` and `publish: build` make staleness and pre-flight checks structural rather
than remembered.

### 6. Inline, don't delegate

Every recipe body is inlined — the runner never calls the scripts ([01](01-dual-standalone-
interfaces.md)). The verb→command mapping is the same one used by the scripts ([02](02-
canonical-verb-interface.md)), so the two stay easy to keep in parity.

## The `shellrc` heredoc problem (worked example)

A naïve `shellrc` uses a heredoc, which needs `.ONESHELL`:

```make
shellrc:            ## ❌ breaks on Make 3.81
	cat <<-EOF
	export PATH=...
	EOF
```

Portable version — one `printf` per line, with shell detection isolated to a single line:

```make
shellrc: ## Print shell config snippet
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias t="<tool> test"'
	@s=$${SHELL##*/}; [ "$$s" = zsh ] || [ "$$s" = bash ] || s=zsh; \
	  printf 'eval "$$(<tool> completion %s)"\n' "$$s"
```

Note `$$` → Make escapes to a literal `$` for the shell; single-quoted `printf` formats
avoid both Make and shell expansion except where intended.

## Choosing the runner for other languages

The *pattern* (self-documenting, portable, inlined, arg-forwarding) is runner-agnostic:

| Runner | Self-doc help | "Oldest version" caveat |
|--------|---------------|-------------------------|
| GNU Make | `grep '##'` trick (above) | 3.81 lacks `.ONESHELL`/`.SHELLFLAGS` |
| `just` | built-in `just --list` + doc comments | pick a min version; `just` is newer-only |
| `Taskfile` (go-task) | built-in `task --list` + `desc:` | YAML, no shell-version trap |
| npm scripts | none native (add a `help` script) | cross-platform shell differences |

If you adopt `just`/`Taskfile`, you get help and one-shell-per-recipe for free, so the 3.81
caveats vanish — but you add a tool install, which trades against the "no extra installs"
goal. Make wins when "works on a bare machine" matters most.

## Reference

- `../../poetry/Makefile`, `../../uv/Makefile`, `../../pip/Makefile`, `../../pipx/Makefile`
  — all four are 3.81-safe, self-documenting, inlined, and were verified running on GNU
  Make 3.81 in this repo.
- `../../pip/Makefile` `install` target — the single-line `if/fi` collapse.
