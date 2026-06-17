# Node.js local-dev + CI setup (four toolchains)

Standalone development-environment and CI scaffolding for a Node.js project, provided
as **four parallel, self-contained variants** — pick the one that matches your stack:

| Variant          | Installs deps with         | Builds artifact with     | Publishes with               |
| ---------------- | -------------------------- | ------------------------ | ---------------------------- |
| [`pnpm/`](pnpm)  | `pnpm install`             | `pnpm pack` → `dist/*.tgz` | `pnpm publish`             |
| [`npm/`](npm)    | `npm install` / `npm ci`   | `npm pack` → `dist/*.tgz`  | `npm publish`              |
| [`yarn/`](yarn)  | `yarn install` (Berry v4)  | `yarn pack` → `dist/*.tgz` | `yarn npm publish`         |
| [`nx/`](nx)      | `npm install` (+ Nx)       | `nx run demo:build`        | `nx run demo:build` + `npm publish` |

Each variant is a complete, copy-pasteable directory. Nothing is shared between them, so
you can lift a single folder into your own repo and delete the rest.

`pnpm` / `npm` / `yarn` are the three package managers; `nx` is the **orchestrator-idiom**
variant — it drives the same verbs through Nx project targets (the way `pipx` in the Python
set honors an installer idiom rather than pretending to be a library manager). Adding `bun`
is trivial: copy any package-manager variant and swap the commands (`bun install`,
`bun test`, `bun pm pack`).

## The "standalone" contract

Inside every variant there are **two independent ways to drive the same workflow**, and
neither depends on the other:

1. **`.bin/*.sh`** — plain Bash scripts. Each script is fully self-contained: it sets its
   own strict-mode flags and helpers and requires no other file in the repo. Run any one
   directly, e.g. `./.bin/test.sh`.
2. **`Makefile`** — every recipe is inlined. The Makefile never shells out to `.bin/`, so
   `make test` works even if `.bin/` is deleted (and vice-versa).

This intentional duplication is the point: a contributor with only `make`, or only the
scripts, or only the CI runner, can build/lint/test/publish without the others.

> Note: a `package.json` `scripts` block is the *third*, ecosystem-native surface. To keep
> the standalone contract honest the scripts here stay thin (or absent) — the two
> authoritative surfaces are the Makefile and `.bin/`, exactly as in the Python set.

## Common interface (identical verbs across all four)

| Command        | What it does                                                  |
| -------------- | ------------------------------------------------------------ |
| `doctor`       | Verify Node + the package manager are installed and on `PATH` |
| `setup`        | Enable the package manager (corepack) + install deps from scratch |
| `install`      | Install / sync dependencies from the lockfile                |
| `lint`         | `prettier --check` (+ `eslint` where configured); read-only  |
| `format`       | `prettier --write` (+ `eslint --fix`); mutating              |
| `test`         | `node --test` (Node's built-in runner; extra args forwarded) |
| `build`        | Pack a publishable tarball into `dist/`                       |
| `publish`      | Publish the package to the npm registry                      |
| `publish-test` | Dry-run publish (Node's analog of TestPyPI — prints what would ship) |
| `clean`        | Remove build artifacts and tool caches                       |
| `shellrc`      | Print the shell snippet (PATH, aliases, completions)         |

Run via either interface:

```bash
cd pnpm            # or npm / yarn / nx
make help          # list targets
make setup test    # Makefile interface
./.bin/setup.sh    # equivalent script interface
./.bin/test.sh
```

### Why `node --test`?

The example uses Node's **built-in test runner** (`node --test`, stable since Node 18) so
the scaffold is green out of the box with **zero test-framework dependency** — you can
verify it without a registry round-trip. Swap in `vitest`/`jest` by changing one line in
the `test` verb and adding the dev dependency.

## Shell integration

`make shellrc` (or `./.bin/shellrc.sh`) prints a block tuned to the chosen toolchain —
`PATH` fixes for the package manager's global bin, productivity aliases, and tab-completion
wiring. Append it to your `~/.zshrc` / `~/.bashrc`:

```bash
cd pnpm && ./.bin/shellrc.sh >> ~/.zshrc
```

## CI

Each variant ships `.github/workflows/ci.yml`. Because GitHub Actions only discovers
workflows under the **repository root** `.github/workflows/`, copy the one you want up to
the root when adopting a variant:

```bash
mkdir -p ../../.github/workflows
cp pnpm/.github/workflows/ci.yml ../../.github/workflows/ci-pnpm.yml
```

Publishing in CI uses [npm provenance](https://docs.npmjs.com/generating-provenance-statements)
on tag pushes — the workflow mints an OIDC token (`id-token: write`) and `npm publish
--provenance` attaches a verifiable build attestation, so **no long-lived `NODE_AUTH_TOKEN`
secret is required** for provenance. A token-based fallback (for the actual registry auth)
is documented inline in each workflow.

## Supply-chain cooldown (optional)

To quarantine freshly published dependency versions against supply-chain attacks, add a
minimum-release-age policy: `min-release-age` in `.npmrc` (npm ≥ 11.10.0) or
`minimumReleaseAge` in `pnpm-workspace.yaml` (pnpm ≥ 10.16.0). Left out of the templates so
they stay minimal; wire it in per your org's policy.
