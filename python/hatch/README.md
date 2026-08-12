# demo-hatch

Example package demonstrating the **Hatch** local-dev + CI setup.

```bash
make setup   # install hatch + create the project env
make test    # run the suite (hatch test)
make matrix  # run the suite on every Python in the matrix
make version # print the current version (make version ARGS=minor bumps it)
make build   # build sdist + wheel
```

Both `make <target>` and `./.bin/<target>.sh` work independently.

## What Hatch adds over a plain build backend

- **Managed environments** — `hatch test` / `hatch fmt` create and cache their own envs;
  there is no `.venv` to activate and no dev dependencies to install by hand.
- **Matrix testing** — `[[tool.hatch.envs.hatch-test.matrix]]` in `pyproject.toml` lists the
  interpreters; `hatch test --all` runs them all. Missing interpreters can be fetched with
  `hatch python install all`.
- **Version management** — `hatch version` reads `src/demo_hatch/__init__.py`;
  `hatch version minor` bumps it in place.
- **Publishing** — `hatch publish` uploads `dist/*` (`-r test` targets TestPyPI).

`hatch fmt` normally applies Hatch's own bundled ruff ruleset. This project sets
`[tool.hatch.envs.hatch-static-analysis] config-path = "none"` so the `[tool.ruff]` table in
`pyproject.toml` is the single source of lint/format truth instead.
