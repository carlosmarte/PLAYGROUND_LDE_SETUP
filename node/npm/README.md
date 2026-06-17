# demo-npm

Example package demonstrating the **npm** local-dev + CI setup.

```bash
make setup   # npm install
make test    # run the suite (node --test)
make build   # pack a publishable tarball into dist/
```

Both `make <target>` and `./.bin/<target>.sh` work independently — neither calls the other.
