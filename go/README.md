# Go local-dev + CI setup (four variants)

Standalone development-environment and CI scaffolding for a Go project, provided as
**four parallel, self-contained variants**. Go has a single dependency manager (Go
modules), so the variants differ along the **task-runner** and **lint** axes rather
than the package-manager axis — pick the one that matches your stack:

| Variant            | Task-runner surface | Lint engine                | Notable                                   |
| ------------------ | ------------------- | -------------------------- | ----------------------------------------- |
| [`gomod/`](gomod)  | `Makefile`          | `gofmt` + `go vet`         | Baseline — green with **only Go**, no extra tools |
| [`golangci/`](golangci) | `Makefile`     | `golangci-lint` + `gofmt`  | De-facto aggregator linter; `setup` installs it |
| [`task/`](task)    | `Taskfile.yml` (go-task) | `gofmt` + `go vet`    | Runner-idiom: `task --list`, one-shell-per-recipe |
| [`mage/`](mage)    | `magefile.go` (Mage) | `gofmt` + `go vet`       | Runner-idiom: build logic written in Go itself |

Each variant is a complete, copy-pasteable directory. Nothing is shared between them,
so you can lift a single folder into your own repo and delete the rest. `gomod` is the
plain baseline; `golangci` swaps in the comprehensive linter; `task` and `mage` swap
the runner (the way `nx` in the Node set and `pipx` in the Python set honor an
orchestrator idiom rather than the lowest common denominator).

## The "standalone" contract

Inside every variant there are **two independent ways to drive the same workflow**, and
neither depends on the other:

1. **`.bin/*.sh`** — plain Bash scripts. Each script is fully self-contained: it sets
   its own strict-mode flags and helpers, locates its own root, and requires no other
   file in the repo. Run any one directly, e.g. `./.bin/test.sh`.
2. **The task runner** — `Makefile` (gomod, golangci), `Taskfile.yml` (task), or
   `magefile.go` (mage). Every recipe is inlined; the runner never shells out to
   `.bin/`, so `make test` / `task test` / `mage test` works even if `.bin/` is deleted
   (and vice-versa).

This intentional duplication is the point: a contributor with only the runner, or only
the scripts, or only the CI runner, can build/lint/test without the others.

## Common interface (identical verbs across all four)

| Command   | What it does                                                          |
| --------- | -------------------------------------------------------------------- |
| `doctor`  | Verify Go (+ the variant's runner/linter) are installed and on `PATH` |
| `setup`   | Download modules from scratch (+ install the variant's tool if missing) |
| `install` | `go mod download` + `go mod verify` (exact, reproducible)             |
| `lint`    | `gofmt` format check + `go vet` / `golangci-lint`; read-only         |
| `format`  | `gofmt -w` (+ `goimports` / `--fix` where configured); mutating      |
| `test`    | `go test ./...` (extra args forwarded)                               |
| `build`   | Compile the example CLI into `dist/demo`                             |
| `publish` | Print the Go release procedure (Go has no registry — see below)      |
| `clean`   | Remove `dist/` + clear the test cache (module cache kept)            |
| `shellrc` | Print the shell snippet (PATH, aliases, completions)                |

Run via either interface:

```bash
cd gomod                 # or golangci / task / mage
make help                # (gomod, golangci)   |  task --list   |  mage -l
make setup test          # runner interface
./.bin/setup.sh          # equivalent script interface
./.bin/test.sh
```

### Why no `publish` upload?

Go has **no central package registry**. A library is "published" by pushing a version
tag to its VCS; the module proxy (`proxy.golang.org`) indexes the tag on first
`go get`. So `publish` is non-applicable as an upload step — per the pattern library it
stays present but prints the actual release procedure instead of pretending to upload:

```bash
git tag v0.1.0 && git push origin v0.1.0     # the entire "publish" for a library
go get example.com/demo@v0.1.0               # how consumers pull it
```

For **binary** releases, tag a version and let [GoReleaser](https://goreleaser.com/)
build and upload to GitHub Releases — keylessly, using the workflow's `GITHUB_TOKEN`
(no long-lived secret). Each CI template includes a guarded `release` job for this
(disabled until you add a `.goreleaser.yaml`).

### Why the example is dependency-free

The example is a tiny library (`Greet`) plus a one-file CLI (`cmd/demo`) with **no
third-party imports**, so every variant is green out of the box with no `go.sum`, no
network, and no registry round-trip. The standard-library `testing` package runs the
tests. Add dependencies and enable module caching in CI for a real project.

## Shell integration

`make shellrc` / `task shellrc` / `mage shellrc` (or `./.bin/shellrc.sh`) prints a block
tuned to the variant — a `PATH` fix for `$(go env GOPATH)/bin` (where `go install` drops
tools), productivity aliases, and tab-completion wiring for the variant's tool. Append it
to your `~/.zshrc` / `~/.bashrc`:

```bash
cd gomod && ./.bin/shellrc.sh >> ~/.zshrc
```

## Toolchain version management (mise / asdf / Go-native)

Picking *which* Go (and tool) version is on `PATH` is an **orthogonal** concern — it
cuts across all four variants rather than being a fifth variant. So it is **not** modeled
as a sibling directory; it is an optional, additive layer that any variant can opt into
without breaking the standalone contract (every verb is still green with only a `PATH`
`go` at the `go.mod` minimum). Use cases, in recommended order:

1. **Go-native `toolchain` directive — preferred, zero extra tools.** Go 1.21+ self-manages
   its compiler version. Pin it in `go.mod` and let the toolchain fetch the exact version:

   ```bash
   go get go@1.23.4        # writes `toolchain go1.23.4` into go.mod
   export GOTOOLCHAIN=auto # default: download the pinned toolchain on demand
   ```

   This needs no third-party manager and matches the `gomod` "green with only Go" ethos.
   It pins the **compiler** only — not `golangci-lint` / `task` / `mage` (those stay on
   `setup`/`go install`).

2. **`mise` — recommended when you want one manager across this repo's five languages.**
   Each variant ships an optional [`.tool-versions`](https://mise.jdx.dev/configuration.html)
   pinning the local dev versions (compiler + the variant's tool, where a plugin exists).
   `mise` reads it (and supersedes the Go-only, largely-unmaintained **`gvm`**, which we
   do **not** recommend):

   ```bash
   cd golangci && mise install   # installs golang 1.23.4 + golangci-lint 2.12.2 from .tool-versions
   ```

3. **`asdf` — supported for free.** The same `.tool-versions` file is asdf's native format,
   so `asdf install` works identically. Standardizing on the one file covers both tools.

`doctor` reports the active pin if `mise`/`asdf` is present and otherwise warns
**non-fatally** that it's falling back to the `PATH` `go` — the pin never becomes a hard
dependency. The `.tool-versions` files pin the verified `1.23.4`; bump them (or the
`toolchain` directive) as you move the local baseline. CI still tests the full version
matrix below regardless of any local pin.

## CI

Each variant ships `.github/workflows/ci.yml`. Because GitHub Actions only discovers
workflows under the **repository root** `.github/workflows/`, copy the one you want up to
the root when adopting a variant:

```bash
mkdir -p ../../.github/workflows
cp gomod/.github/workflows/ci.yml ../../.github/workflows/ci-go-gomod.yml
```

Each workflow tests across a Go version matrix (1.21 / 1.22 / 1.23) on every push/PR and
runs the same verbs you run locally. The tag-gated `release` job is keyless (OIDC /
`GITHUB_TOKEN`, no stored registry token).

## Verified

The `gomod` variant was exercised end-to-end through **both** surfaces
(`doctor → setup → lint → test → build → publish → clean`, Makefile and `.bin/`) on
Go 1.23.4 / GNU Make 3.81. The `task` and `mage` variants require their runner installed
(`setup` does this); their `.bin/` surface runs with only Go.
