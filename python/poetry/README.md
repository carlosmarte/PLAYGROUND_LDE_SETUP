# demo-poetry

Example package demonstrating the **Poetry** local-dev + CI setup.

```bash
make setup   # install poetry + deps
make test    # run the suite
make build   # build sdist + wheel
```

Both `make <target>` and `./.bin/<target>.sh` work independently.
