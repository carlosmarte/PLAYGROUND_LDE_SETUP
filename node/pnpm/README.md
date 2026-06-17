# demo-pnpm

Example package demonstrating the **pnpm** local-dev + CI setup.

```bash
make setup   # enable pnpm (corepack) + install deps
make test    # run the suite (node --test)
make build   # pack a publishable tarball into dist/
```

Both `make <target>` and `./.bin/<target>.sh` work independently — neither calls the other.
