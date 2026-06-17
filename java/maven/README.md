# demo-maven

Example package demonstrating the **Maven** local-dev + CI setup.

```bash
make setup   # bootstrap ./mvnw + resolve deps
make test    # mvn test (JUnit 5)
make build   # mvn package -> target/*.jar
```

Both `make <target>` and `./.bin/<target>.sh` work independently — neither calls the other.
Every verb prefers the project wrapper `./mvnw` once `setup` has generated it (override with
`MVN=…`).
