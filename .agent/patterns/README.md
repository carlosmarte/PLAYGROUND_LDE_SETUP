# Local-dev + CI scaffolding patterns

A language- and package-manager-agnostic pattern library distilled from the nine Python
toolchain setups in this repo (`../../uv`, `../../poetry`, `../../hatch`, `../../setuptools`,
`../../flit`, `../../twine`, `../../semantic-release`, `../../pip`, `../../pipx`). The
patterns are written so they transfer to **any** ecosystem — Node (npm/pnpm/yarn/bun),
Rust (cargo), Go (go modules), Ruby (bundler), .NET, etc.

The Python folders are the **reference implementation**; these docs are the **portable
spec**. When you scaffold a setup for a new language, read the pattern, then copy the
shape — not the Python commands.

## The patterns

| # | Pattern | One-line intent |
|---|---------|-----------------|
| [01](01-dual-standalone-interfaces.md) | **Dual standalone interfaces** | Ship two independent drivers (scripts + task-runner); neither depends on the other. |
| [02](02-canonical-verb-interface.md) | **Canonical verb interface** | A fixed verb vocabulary (`doctor setup install lint format test build publish clean shellrc`) mapped per toolchain. |
| [03](03-self-contained-script.md) | **Self-contained script** | Each script sets its own strict mode, helpers, and root; runnable in isolation. |
| [04](04-portable-task-runner.md) | **Portable task runner** | A self-documenting, dependency-free, old-version-safe Makefile (or equivalent). |
| [05](05-shell-integration.md) | **Shell integration emitter** | A `shellrc` verb that *prints* PATH/alias/completion config instead of mutating rc files. |
| [06](06-ci-and-publish.md) | **CI + tag-gated publish** | Matrix test on PR/push; publish only on version tags via keyless OIDC. |
| [07](07-multi-variant-and-example.md) | **Multi-variant layout + runnable example** | Parallel self-contained variants, each with a tiny green example project. |

## How they compose

```
multi-variant layout (07)
└── per variant:
    ├── canonical verbs (02) ─── implemented twice:
    │     ├── self-contained scripts (03)  ─┐
    │     └── portable task runner (04)     ├─ dual standalone interfaces (01)
    │                                       ┘
    ├── shellrc emitter (05)            (one verb, both interfaces)
    ├── CI + publish (06)               (calls the same verbs)
    └── runnable example (07)           (makes every verb green out of the box)
```

## Core principles (the "why")

1. **Two ways in, zero coupling.** A contributor with only `make`, only the scripts, or
   only the CI runner can do everything. See [01](01-dual-standalone-interfaces.md).
2. **Same verbs everywhere.** Muscle memory transfers across languages and across the two
   interfaces. See [02](02-canonical-verb-interface.md).
3. **No hidden prerequisites.** Strict mode, explicit tool discovery, env-overridable tool
   names, and a `doctor` verb make failures loud and early.
4. **Print, don't mutate.** Anything that would touch a user's environment (rc files) is
   emitted to stdout for the user to redirect. See [05](05-shell-integration.md).
5. **Secrets never live in the repo.** Publish reads credentials from the environment /
   keychain / OIDC. See [06](06-ci-and-publish.md).
6. **Portability over cleverness.** Target the *oldest* runner you must support (here: GNU
   Make 3.81). See [04](04-portable-task-runner.md).

## Adoption checklist for a new language

- [ ] Pick the toolchain(s). One variant directory per toolchain ([07](07-multi-variant-and-example.md)).
- [ ] Fill the verb→command mapping table for the toolchain ([02](02-canonical-verb-interface.md)).
- [ ] Implement each verb as a self-contained script ([03](03-self-contained-script.md)).
- [ ] Re-implement each verb inline in the task runner ([04](04-portable-task-runner.md)).
- [ ] Add the `shellrc` emitter ([05](05-shell-integration.md)).
- [ ] Add matrix CI + tag-gated publish ([06](06-ci-and-publish.md)).
- [ ] Add a minimal runnable example so every verb is green ([07](07-multi-variant-and-example.md)).
- [ ] Verify *both* interfaces independently (run scripts with the runner deleted, and vice-versa).
