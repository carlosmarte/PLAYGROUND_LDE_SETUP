# demo (Go — standard toolchain)

Example module demonstrating the **standard Go toolchain** local-dev + CI setup
(`go` + `gofmt` + `go vet`, driven by a Makefile). Green out of the box with **no
extra tools** beyond Go itself.

```bash
make setup        # download modules
make test         # run the suite
make build        # compile -> dist/demo
./dist/demo Go    # -> Hello, Go!
```

Both `make <target>` and `./.bin/<target>.sh` work independently — delete either
surface and the other still does everything (see [../README.md](../README.md)).
