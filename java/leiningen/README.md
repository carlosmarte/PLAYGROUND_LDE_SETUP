# demo-leiningen

Example package demonstrating the **Leiningen** (Clojure) local-dev + CI setup.

```bash
make setup   # lein deps
make test    # lein test (clojure.test)
make build   # lein jar -> target/*.jar
```

Both `make <target>` and `./.bin/<target>.sh` work independently — neither calls the other.
Tests use `clojure.test` (built into Clojure — no extra test dependency). Install Leiningen
itself via SDKMAN (`sdk install leiningen`) or the official `lein` script; override with
`LEIN=…`.
