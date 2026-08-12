# demo-flit

Example package demonstrating the **Flit** local-dev + CI setup.

```bash
make setup   # install flit + create .venv and install the project (symlinked)
make test    # run the suite
make build   # build sdist + wheel with flit
```

Both `make <target>` and `./.bin/<target>.sh` work independently.

## Flit's contract

Flit is the minimalist: it **builds and publishes**, and does nothing else. There is no
lockfile, no environment manager, no task runner — that's the point.

- **Metadata comes from the module.** `version` and `description` are declared `dynamic` in
  `pyproject.toml` and read from `src/demo_flit/__init__.py`'s `__version__` and docstring.
  One source of truth, no duplication to drift.
- **`flit install --symlink`** puts a symlink in site-packages instead of a copy, so edits
  are live — Flit's equivalent of an editable install.
- **`flit build`** produces `dist/*.whl` + `dist/*.tar.gz`; **`flit publish`** uploads them
  (reading `~/.pypirc`, or `FLIT_USERNAME` / `FLIT_PASSWORD` / `FLIT_INDEX_URL`).
- **sdist contents:** Flit 4 defaults to `--no-use-vcs` (include only what's needed to
  install). Pass `--use-vcs` to `build`/`publish` to include every checked-in file instead.

Starting a package from scratch? `flit init` writes the `pyproject.toml` for you.
