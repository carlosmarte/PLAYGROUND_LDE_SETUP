# demo-uv

Example package demonstrating the **uv** local-dev + CI setup.

```bash
make setup   # install uv + sync env
make test    # run the suite
make build   # build sdist + wheel
```

Both `make <target>` and `./.bin/<target>.sh` work independently.
