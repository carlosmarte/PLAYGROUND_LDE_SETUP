# Pattern 01 — Dual standalone interfaces

## Intent

Provide **two independent ways to drive the same workflow**, where each interface is
complete on its own and neither calls the other. A contributor (or CI runner, or pre-commit
hook) that has access to only one interface can still do everything.

## Problem

The common "thin task runner" approach makes the `Makefile`/`package.json scripts` shell
out to scripts in `bin/`:

```make
test:        ## ❌ couples the two interfaces
	./bin/test.sh
```

Now deleting `bin/` breaks `make`, and running the runner is a prerequisite for the scripts
to be discoverable. The interfaces are entangled, and a minimal environment (CI image with
only `make`, a hook with only the script) is under-served.

## Solution

Implement the workflow **twice**, fully, in two surfaces that share nothing at runtime:

1. **Scripts** — one self-contained executable per verb (see [03](03-self-contained-script.md)).
2. **Task runner** — every recipe inlined (see [04](04-portable-task-runner.md)).

The duplication is intentional and bounded: each verb is a few lines, and the two copies
are trivially diffable. The payoff is that each surface is a hard dependency boundary.

```
┌──────────────────┐        ┌──────────────────┐
│  task runner      │        │  scripts          │
│  (Makefile/just/  │        │  (.bin/*.sh /     │
│   npm scripts)    │        │   bin/*.ps1 …)    │
│                   │        │                   │
│  test: <inline>   │   ⊥    │  test.sh: <inline>│   ⊥ = no edge between them
└──────────────────┘        └──────────────────┘
        │                            │
        └───────── same verbs ───────┘   (Pattern 02)
```

## Rules

- **No edge between the surfaces.** The runner must not invoke a script, and a script must
  not invoke the runner. (A script *may* call another script if you accept that coupling,
  but the reference impl keeps even scripts independent — see [03](03-self-contained-script.md).)
- **Behavioral parity.** `make test` and `./.bin/test.sh` must do the same thing. Keep the
  command bodies close enough to eyeball-diff.
- **Same verb names** in both surfaces ([02](02-canonical-verb-interface.md)).

## Generic shape (any language)

| Ecosystem | Surface A (task runner) | Surface B (scripts) |
|-----------|-------------------------|---------------------|
| Python (this repo) | `Makefile` | `.bin/*.sh` |
| Node | `package.json` `scripts` **or** `Makefile`/`just` | `scripts/*.mjs` or `*.sh` |
| Rust | `Makefile`/`cargo-make` | `xtask` binary or `*.sh` |
| Go | `Makefile`/`Taskfile` | `*.sh` or a `tools` package |
| Polyglot | `just` / `Taskfile.yml` | shell or per-language scripts |

> The two surfaces don't have to be "Make + bash". Any two of {Make, just, Taskfile, npm
> scripts, a compiled `xtask`, shell scripts} work, as long as they're independent.

## Verification (the acceptance test for this pattern)

Prove independence, don't assume it:

```sh
# Surface B works without Surface A
mv Makefile Makefile.bak && ./.bin/setup.sh && ./.bin/test.sh && mv Makefile.bak Makefile

# Surface A works without Surface B
mv .bin .bin.bak && make setup && make test && mv .bin.bak .bin
```

## Trade-offs

- **Cost:** logic exists in two places. Mitigate by keeping each verb tiny and by mapping
  both to the same toolchain command ([02](02-canonical-verb-interface.md)) — the body is
  usually one line.
- **Drift risk:** the two copies can diverge. Mitigate with a CI job that runs the same
  verb through both surfaces (see [06](06-ci-and-publish.md)).

## Reference

- `../../uv/Makefile` and `../../uv/.bin/*.sh` — same verbs, no cross-calls.
- Verified live in this repo: the `uv` variant was exercised end-to-end through *both*
  surfaces independently.
