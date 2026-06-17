# demo-nx

Example package demonstrating the **Nx** local-dev + CI setup — a standalone single-project
Nx workspace. Nx is the _orchestrator-idiom_ variant of this set: the canonical verbs map to
Nx targets and built-in commands rather than to a package manager directly.

```bash
make setup   # npm install (Nx is a dev dependency)
make test    # nx test demo  (node --test under the hood)
make build   # nx build demo (packs a tarball into dist/)
```

Both `make <target>` and `./.bin/<target>.sh` work independently — neither calls the other.

| Verb     | Nx mapping                                      |
| -------- | ----------------------------------------------- |
| `lint`   | `nx format:check --all` (Prettier, built-in)    |
| `format` | `nx format:write --all`                         |
| `test`   | `nx test demo` (`run-commands` → `node --test`) |
| `build`  | `nx build demo` (`run-commands` → `npm pack`)   |

Underlying deps install with `npm`; swap to pnpm/yarn by changing the `setup`/`install`
verbs. ESLint can be added idiomatically via the `@nx/eslint` plugin (kept out here to stay
minimal — `lint` uses Nx's built-in Prettier check).
