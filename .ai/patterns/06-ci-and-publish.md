# Pattern 06 — CI + tag-gated publish

## Intent

One CI workflow that (a) **tests across a version matrix** on every push/PR and (b)
**publishes only on version tags**, using **keyless OIDC** so no long-lived registry token
lives in the repo or CI secrets.

## Problem

Common failure modes: publishing on every green build; storing a registry token as a
long-lived secret (broad blast radius if leaked); CI that runs different commands than
developers run locally (so "works on my machine" ≠ "passes CI").

## Solution — two jobs, gated

```
on: push (branches + tags), pull_request
│
├── job: test      ← runs on every push/PR, across a version matrix
│     setup → install → lint → test        (the canonical verbs, Pattern 02)
│
└── job: publish   ← needs: test; if: ref is a version tag
      build → upload-via-OIDC
```

### 1. CI calls the canonical verbs

CI runs the **same verbs** developers run ([02](02-canonical-verb-interface.md)) — ideally
the same interface. This guarantees local/CI parity and exercises one of the two standalone
surfaces ([01](01-dual-standalone-interfaces.md)). (Bonus: run a verb through *both* surfaces
in CI to detect drift between them.)

### 2. Version matrix

Test across the language versions you support; `fail-fast: false` so one version's failure
doesn't mask the others.

```yaml
strategy:
  fail-fast: false
  matrix:
    version: ["<oldest-supported>", "<mid>", "<latest>"]
```

### 3. Tag-gated publish

The publish job only runs for version tags and only after tests pass:

```yaml
publish:
  needs: test
  if: startsWith(github.ref, 'refs/tags/v')
```

### 4. Keyless publish via OIDC (no stored token)

Grant the job `id-token: write` and let the registry verify the workflow's OIDC identity
(PyPI Trusted Publishing, npm provenance, crates.io OIDC, GCP/AWS workload identity, …).
No `*_API_TOKEN` secret to rotate or leak.

```yaml
permissions:
  id-token: write          # mint an OIDC token for the registry to verify
environment: <registry>    # optional: gate behind a protected environment
```

Always document a **token fallback** inline (commented) for registries/orgs that can't use
OIDC yet — reading the token from a CI secret via the env, never the repo.

## Secrets discipline (applies to local + CI)

- **Never commit credentials.** `publish` reads them from env / keychain / OIDC only.
- **Prefer OIDC > short-lived token > long-lived token.**
- **Scope environments.** Put publish behind a protected CI "environment" with required
  reviewers for production registries.
- **Build then verify then upload.** Run an artifact integrity check (`twine check`,
  `npm pack --dry-run`, etc.) before upload.

## Cross-ecosystem mapping

| Concern | Python (PyPI) | Node (npm) | Rust (crates.io) | Container (GHCR) |
|---------|---------------|------------|------------------|------------------|
| keyless publish | Trusted Publishing (`id-token: write`) | npm provenance (`--provenance`, `id-token: write`) | crates.io OIDC / trusted publishing | GHCR via `GITHUB_TOKEN`/OIDC |
| integrity check | `twine check dist/*` | `npm pack` dry-run | `cargo publish --dry-run` | image scan |
| matrix axis | Python 3.9/3.11/3.12 | Node 18/20/22 | stable/beta/MSRV | platforms/arch |

## Repo-layout caveat (monorepo / multi-variant)

CI runners discover workflows only at the **repository root** `.github/workflows/`. When
variants each ship a template workflow in their own subtree (as in this repo), the adopter
copies the chosen one to the root and sets `working-directory:` (or `paths:` filters) to the
variant's subdir. Document this so the templates aren't mistaken for active workflows.

## Reference

- `../../uv/.github/workflows/ci.yml` — matrix test + OIDC publish via `astral-sh/setup-uv`.
- `../../poetry/.github/workflows/ci.yml`, `../../pip/.github/workflows/ci.yml`,
  `../../pipx/.github/workflows/ci.yml` — same shape, per-toolchain steps, token fallback
  commented inline.
