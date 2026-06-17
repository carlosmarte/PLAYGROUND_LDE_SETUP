# demo-yarn

Example package demonstrating the **yarn** (Berry v4, via corepack) local-dev + CI setup.

```bash
make setup   # enable yarn (corepack) + install deps
make test    # run the suite (node --test)
make build   # pack a publishable tarball into dist/
```

Both `make <target>` and `./.bin/<target>.sh` work independently — neither calls the other.

`.yarnrc.yml` pins the **node-modules** linker so binaries and `node --test` resolve exactly
as they do under npm/pnpm. Remove it to use Yarn's default Plug'n'Play linker.
