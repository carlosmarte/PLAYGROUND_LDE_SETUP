# demo-semantic-release

Example package demonstrating the **python-semantic-release** local-dev + CI setup — the
variant where nobody chooses the version number.

```bash
make setup      # create .venv + install the project and the release tooling
make test       # run the suite
make version    # what version do the commits imply? (changes nothing)
make dry-run    # rehearse the entire release (--noop)
make release    # bump -> changelog -> commit -> tag -> push -> GitHub release
```

Both `make <target>` and `./.bin/<target>.sh` work independently.

## How the version is decided

The commit messages are the input. [Conventional Commits](https://www.conventionalcommits.org/)
map onto SemVer:

| Commit subject | Bump | 0.1.0 becomes |
| -------------- | ---- | ------------- |
| `fix: handle empty name` | patch | 0.1.1 |
| `perf: avoid the second pass` | patch | 0.1.1 |
| `feat: add a farewell()` | minor | 0.2.0 |
| `feat!: drop Python 3.8` *(or a `BREAKING CHANGE:` footer)* | major¹ | 0.2.0 |
| `chore: tidy imports`, `docs:`, `ci:`, `test:`, `refactor:` | none | 0.1.0 |

¹ `major_on_zero = false` in `pyproject.toml`: while the package is 0.x a breaking change
bumps the minor. Set it to `true` once you ship 1.0.0.

Nothing on that list is enforced by this scaffold — a non-conforming commit simply doesn't
trigger a release. Add [commitizen](https://commitizen-tools.github.io/commitizen/) or a
`commit-msg` hook if you want the format checked at commit time.

## What `release` actually does

`semantic-release version` performs the whole sequence, and it is **not idempotent** —
rehearse with `make dry-run` first:

1. reads every commit since the last `v*` tag and computes the bump;
2. writes the new version to **both** locations in `pyproject.toml` (`version_toml`) and
   `src/demo_semantic_release/__init__.py` (`version_variables`);
3. inserts a release section into `CHANGELOG.md` at the `<!-- version list -->` marker,
   leaving anything you wrote above it intact;
4. commits (`chore(release): vX.Y.Z`), tags `vX.Y.Z`, and pushes both;
5. runs `build_command` to produce `dist/`;
6. creates the GitHub release (needs `GH_TOKEN` / `GITHUB_TOKEN`).

Uploading to **PyPI is a separate step** — `semantic-release publish` (`make vcs-publish`)
attaches artifacts to the *GitHub* release, not to an index. `make publish` runs Twine for
that, and in CI the OIDC action does it.

| Verb | Command | Where it goes |
| ---- | ------- | ------------- |
| `make version` | `semantic-release version --print` | nowhere — prints the next version |
| `make dry-run` | `semantic-release --noop version` | nowhere — logs what would happen |
| `make release` | `semantic-release version` | git: commit, tag, push, GitHub release |
| `make vcs-publish` | `semantic-release publish` | GitHub release assets |
| `make publish` | `twine upload dist/*` | PyPI |

Local releases need `--local` (`./.bin/release.sh --local`) if you want the bump, changelog
and tag without pushing anything.

## In CI

The shipped workflow releases on every push to `main` — merge a `feat:` and the version,
changelog, tag, GitHub release and PyPI upload all happen without a human picking a number.
The action exposes `released`, `version` and `tag` outputs, so downstream jobs (docs,
containers, announcements) can be gated on whether a release actually happened.

Two things it needs: `fetch-depth: 0` on checkout (a shallow clone has no history to read),
and `contents: write` permission (the bump commit and tag are pushed by the workflow).
