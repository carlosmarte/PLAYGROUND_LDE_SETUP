# Pattern 07 — Multi-variant layout + runnable example

## Intent

When a language has several competing toolchains, ship **one self-contained variant
directory per toolchain** — each independently copy-pasteable — and give each variant a
**tiny runnable example project** so every verb is green out of the box.

## Problem

- A single "choose your tool" setup riddled with `if poetry … elif uv …` conditionals is
  hard to read, hard to copy, and couples unrelated toolchains.
- A setup with no example project can't be verified: `test`/`build` have nothing to act on,
  so you can't prove the scaffolding actually works before handing it over.

## Solution

### 1. Parallel, self-contained variants

```
<language>/
├── README.md            ← compares variants; states the standalone contract
├── <toolchain-a>/       ← complete, lift-and-go
├── <toolchain-b>/
└── <toolchain-c>/
```

Each variant is a full, independent copy of the structure below. Nothing is shared between
variants, so a consumer lifts one folder and deletes the rest. The top-level README is a
**comparison + index**, not shared code.

### 2. Identical internal shape per variant

```
<toolchain>/
├── .bin/*.sh            ← scripts surface           (Patterns 01, 03)
├── Makefile             ← task-runner surface        (Patterns 01, 04)
├── .github/workflows/   ← CI template                (Pattern 06)
├── .gitignore           ← artifact/env ignores
├── <manifest>           ← pyproject.toml / package.json / Cargo.toml / go.mod
├── src/<pkg>/…          ← minimal example library
├── tests/…              ← one or two trivial tests
└── README.md            ← variant quickstart
```

Same skeleton everywhere ⇒ a reader who learns one variant knows them all; only the
toolchain commands differ.

### 3. Minimal runnable example ("green out of the box")

Each variant includes the smallest real project that makes every verb exercisable:

- one tiny library function (e.g. `greet(name) -> str`),
- one or two tests asserting it,
- a complete manifest with a build backend and a **dev dependency group** (test + lint +
  build + publish tools) so `setup` installs everything the verbs need.

This turns the scaffold into something you can *verify*, not just read: `setup → lint →
test → build` must pass on a clean checkout.

### 4. Toolchain-idiomatic, not lowest-common-denominator

Honor each toolchain's idioms rather than forcing a uniform implementation:

- the lock-compile tool gets an extra `lock` verb;
- the application-installer tool (pipx) installs CLIs in isolation and *injects* the test
  runner into the project's env, instead of pretending it manages libraries;
- dev deps live wherever that ecosystem expects (`[dependency-groups]`, `[project.optional-
  dependencies]`, `devDependencies`, `[dev-dependencies]`).

The **verbs** (Pattern 02) stay identical; the **implementations** stay idiomatic.

## Verification gate (do this before declaring done)

Run the full verb chain through **both** surfaces, for **each** variant whose toolchain is
installed:

```sh
cd <language>/<toolchain>
make setup && make lint && make test && make build && make clean   # surface A
./.bin/setup.sh && ./.bin/lint.sh && ./.bin/test.sh && ./.bin/build.sh && ./.bin/clean.sh  # surface B
```

Then strip machine-specific byproducts (envs, lockfiles tied to your machine, `dist/`,
caches) so the committed scaffold is clean — these are reproducible from `setup`/`lock`.

## Generalizing to other languages

| Language | Plausible variants |
|----------|--------------------|
| Python | uv, poetry, hatch, setuptools, flit, twine, python-semantic-release, pip(+pip-tools), pipx *(this repo)* |
| Node | npm, pnpm, yarn, bun |
| Rust | cargo (+ optional cargo-make / xtask) |
| Ruby | bundler (+ rake) |
| JVM | gradle, maven |

Pick the variants your audience actually uses; each is cheap because they share the spec
(these patterns), only differing in the verb→command mapping.

## Reference

- `../../README.md` — the variant comparison table + standalone contract.
- `../../uv`, `../../poetry`, `../../hatch`, `../../setuptools`, `../../flit`, `../../twine`,
  `../../semantic-release`, `../../pip`, `../../pipx` — nine parallel variants, identical
  skeleton, idiomatic internals, each with a `demo_*` example package and passing tests.
- `../../setuptools` is the sharpest case of "idiomatic, not lowest-common-denominator": its
  example ships an **optional** C extension (`DEMO_BUILD_EXT=1`) so the differentiating
  capability is demonstrated and tested, while a clean checkout still needs no compiler and
  every verb stays green. The test that covers it skips rather than fails when the extension
  is absent.
