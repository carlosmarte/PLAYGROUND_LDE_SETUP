# demo (Go — Mage runner)

Example module demonstrating the Go local-dev + CI setup with
**[Mage](https://magefile.org/)** as the task-runner surface (`magefile.go`, a
Go-native make/rake) instead of a Makefile. This is the runner-idiom variant: the
verbs are identical, only the runner — written in Go itself — differs.

```bash
mage -l           # discover targets (self-documented from the doc comments)
mage setup        # download modules + install mage
mage test         # run the suite
mage build        # compile -> dist/demo
```

The two **independent** surfaces here are the **`magefile.go`** and **`.bin/*.sh`** —
delete either and the other still does everything (see [../README.md](../README.md)).

`magefile.go` carries the `//go:build mage` constraint, so it is invisible to
`go build` / `go vet` / `go test` and never collides with the example library in the
same directory — Mage compiles it with `-tags mage` in a temp dir. It uses only the
standard library, so no extra module dependency is added.
