# JVM local-dev + CI setup (four toolchains)

Standalone development-environment and CI scaffolding for a **JVM** project, provided as
**four parallel, self-contained variants** — pick the one that matches your stack:

| Variant            | Language | Build tool | Tests with        | Builds            | Publishes with        |
| ------------------ | -------- | ---------- | ----------------- | ----------------- | --------------------- |
| [`maven/`](maven)  | Java     | Maven      | JUnit 5           | `mvn package` → `target/*.jar`     | `mvn deploy`        |
| [`gradle/`](gradle)| Java     | Gradle     | JUnit 5           | `gradle build` → `build/libs/*.jar`| `gradle publish`    |
| [`sbt/`](sbt)      | Scala 3  | sbt        | MUnit             | `sbt package` → `target/.../*.jar` | `sbt publish`       |
| [`leiningen/`](leiningen) | Clojure | Leiningen | `clojure.test` | `lein jar` → `target/*.jar`        | `lein deploy`       |

Each variant is a complete, copy-pasteable directory. Nothing is shared between them, so
you can lift a single folder into your own repo and delete the rest. Together they span the
three big JVM languages (Java, Scala, Clojure) — the **verbs** stay identical; the
**implementations** stay idiomatic to each toolchain (Pattern 07).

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

## Build-tool wrappers (Maven & Gradle)

The `maven` and `gradle` variants prefer a project-local **wrapper** (`./mvnw` / `./gradlew`)
when present — the JVM analog of corepack: it pins the exact build-tool version and removes
the "install the right Maven/Gradle first" prerequisite. The wrapper jar is a binary, so it
is **not** committed here; `setup` bootstraps it (`mvn -N wrapper:wrapper` / `gradle wrapper`)
from your system tool, and every later verb auto-detects and prefers it. Override with
`MVN=…` / `GRADLE=…`. (sbt and Leiningen are single launcher scripts installed via SDKMAN /
the official installer, so they need no per-project wrapper.)

## Common interface (identical verbs across all four)

| Command        | What it does                                                       |
| -------------- | ----------------------------------------------------------------- |
| `doctor`       | Verify the JDK + build tool are installed and on `PATH`           |
| `setup`        | From zero: bootstrap the wrapper (where applicable) + resolve deps |
| `install`      | Resolve / download dependencies to the local cache                |
| `lint`         | Format **check** (Spotless / scalafmt / cljfmt); read-only        |
| `format`       | Rewrite sources to canonical style; mutating                      |
| `test`         | Run the test suite; forward extra args                            |
| `build`        | Compile + package a `.jar` into the toolchain's output dir        |
| `publish`      | Deploy artifacts to a remote repository (Maven Central / Packages) |
| `publish-test` | Publish to the **local** repository (`~/.m2` / `~/.ivy2`) — the JVM analog of TestPyPI |
| `clean`        | Remove build output and caches                                    |
| `shellrc`      | Print the shell snippet (PATH, aliases, completions)              |

Run via either interface:

```bash
cd maven           # or gradle / sbt / leiningen
make help          # list targets
make setup test    # Makefile interface
./.bin/setup.sh    # equivalent script interface
./.bin/test.sh
```

## Shell integration

`make shellrc` (or `./.bin/shellrc.sh`) prints a block tuned to the chosen toolchain —
`PATH` fixes (SDKMAN, `~/.local/bin`), productivity aliases, and completion wiring. Append
it to your `~/.zshrc` / `~/.bashrc`:

```bash
cd gradle && ./.bin/shellrc.sh >> ~/.zshrc
```

Most JVM toolchains are installed via [SDKMAN!](https://sdkman.io) (`sdk install java`,
`sdk install maven|gradle|sbt|leiningen`); the `shellrc` block sources SDKMAN if present.

## CI

Each variant ships `.github/workflows/ci.yml`. Because GitHub Actions only discovers
workflows under the **repository root** `.github/workflows/`, copy the one you want up to
the root when adopting a variant:

```bash
mkdir -p ../../.github/workflows
cp gradle/.github/workflows/ci.yml ../../.github/workflows/ci-gradle.yml
```

The publish job runs **only on version tags** and targets **GitHub Packages** using the
per-run, ephemeral `GITHUB_TOKEN` — no long-lived registry secret in the repo. A
Maven Central / Clojars token fallback (read from CI secrets via the environment) is
documented inline in each workflow.
