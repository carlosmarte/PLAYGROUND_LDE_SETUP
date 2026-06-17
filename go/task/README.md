# demo (Go — go-task runner)

Example module demonstrating the Go local-dev + CI setup with
**[go-task](https://taskfile.dev/)** as the task-runner surface (a `Taskfile.yml`)
instead of a Makefile. This is the runner-idiom variant: the verbs are identical,
only the runner differs.

```bash
make() { :; }     # no Make here — use task:
task --list       # discover targets (self-documented via desc:)
task setup        # download modules + install go-task
task test         # run the suite
task test -- -run Greet -v   # args after -- are forwarded to `go test`
task build        # compile -> dist/demo
```

The two **independent** surfaces here are the **`Taskfile.yml`** and **`.bin/*.sh`** —
delete either and the other still does everything (see [../README.md](../README.md)).
go-task gives one-shell-per-recipe and `task --list` for free, so the GNU Make 3.81
caveats don't apply — at the cost of installing the `task` binary.
