# demo-gradle

Example package demonstrating the **Gradle** (Kotlin DSL) local-dev + CI setup.

```bash
make setup   # bootstrap ./gradlew + resolve deps
make test    # gradle test (JUnit 5)
make build   # gradle assemble -> build/libs/*.jar
```

Both `make <target>` and `./.bin/<target>.sh` work independently — neither calls the other.
Every verb prefers the project wrapper `./gradlew` once `setup` has generated it (override
with `GRADLE=…`).
