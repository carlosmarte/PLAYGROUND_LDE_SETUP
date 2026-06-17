# demo-pipx

Example package demonstrating the **pipx** local-dev + CI setup.

pipx manages isolated CLI apps rather than project libraries, so:
- `ruff` is installed as a standalone pipx app,
- the project is installed editable (`pipx install -e .`) and `pytest` is injected into
  its venv (exposed on PATH via `--include-apps`),
- `build` / `twine` run ephemerally through `pipx run`.

```bash
make setup   # install pipx tools + project
make test    # run the suite
make build   # build sdist + wheel
```

Both `make <target>` and `./.bin/<target>.sh` work independently.
