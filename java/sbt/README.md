# demo-sbt

Example package demonstrating the **sbt** (Scala 3) local-dev + CI setup.

```bash
make setup   # resolve deps (sbt update)
make test    # sbt test (MUnit)
make build   # sbt package -> target/scala-3.x/*.jar
```

Both `make <target>` and `./.bin/<target>.sh` work independently — neither calls the other.
The sbt version is pinned in `project/build.properties`; install sbt itself via SDKMAN
(`sdk install sbt`) or Coursier. Override the launcher with `SBT=…`.
