# demo (Go — golangci-lint)

Example module demonstrating the Go local-dev + CI setup with
**[golangci-lint](https://golangci-lint.run/)** — the de-facto aggregator linter —
as the `lint` engine (driven by a Makefile). `setup` installs golangci-lint via its
official, version-agnostic installer.

```bash
make setup        # download modules + install golangci-lint
make lint         # gofmt check + golangci-lint run
make test         # run the suite
make build        # compile -> dist/demo
```

Both `make <target>` and `./.bin/<target>.sh` work independently — delete either
surface and the other still does everything (see [../README.md](../README.md)).

> No `.golangci.yml` is shipped, so golangci-lint runs with its built-in default
> linter set. Add one to tune linters; the schema differs between v1 and v2 — see the
> [configuration docs](https://golangci-lint.run/usage/configuration/).
