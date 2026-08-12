# demo-twine

Example package demonstrating the **build + Twine** local-dev + CI setup — the composed
workflow, where each tool does exactly one job.

```bash
make setup    # create .venv + install the project, build and twine
make test     # run the suite
make build    # python -m build  -> dist/
make check    # twine check --strict dist/*   (metadata + README rendering)
make publish  # check, then twine upload dist/*
```

Both `make <target>` and `./.bin/<target>.sh` work independently.

## What Twine is (and isn't)

Twine is the PyPA's **uploader**. It does not build, does not manage environments, and does
not resolve dependencies — it takes the files already in `dist/` and pushes them to an
index over an authenticated HTTPS connection. The build backend above is interchangeable;
Twine neither knows nor cares which one produced the artifacts.

The split matters because uploading is the one irreversible step: a filename published to
PyPI can never be reused, even after deletion. So the flow is always **build → check →
upload**, never a single fused command.

| Step | Command | Why |
| ---- | ------- | --- |
| Build | `python -m build` | Produces `dist/*.tar.gz` + `dist/*.whl` in an isolated env |
| Verify | `twine check --strict dist/*` | Fails on metadata errors **and** README markup that PyPI would render broken |
| Rehearse | `twine upload --repository testpypi dist/*` | TestPyPI is a real index with throwaway consequences |
| Ship | `twine upload dist/*` | The irreversible one |

## Credentials — pick one, never commit any

1. **Trusted Publishing (OIDC)** — CI only, and the best option: no token exists to leak.
   The shipped workflow uses `pypa/gh-action-pypi-publish`, which speaks the same upload API.
2. **Keyring** — `keyring set https://upload.pypi.org/legacy/ __token__`, then Twine picks
   the token up from your OS keychain with nothing on disk.
3. **`~/.pypirc`** — see `.pypirc.example`; `chmod 600` it.
4. **Environment** — `TWINE_USERNAME=__token__`, `TWINE_PASSWORD=pypi-…`, plus
   `TWINE_NON_INTERACTIVE=1` so a missing credential fails loudly instead of prompting.

Useful flags: `--skip-existing` (idempotent re-uploads), `--attestations` (PEP 740 digital
attestations alongside each file), `--repository-url` (a private index), `--cert` (a
corporate CA bundle — `./.bin/env.sh` wires this up from `LDE_CA_BUNDLE`).
