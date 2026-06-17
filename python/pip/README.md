# demo-pip

Example package demonstrating the **pip + pip-tools** local-dev + CI setup.

```bash
make setup   # create .venv + install
make lock    # pin requirements.txt (pip-compile)
make test    # run the suite
make build   # build sdist + wheel
```

Both `make <target>` and `./.bin/<target>.sh` work independently.
