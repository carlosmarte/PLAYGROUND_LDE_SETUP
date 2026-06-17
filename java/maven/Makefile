# Maven — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

# Prefer the project wrapper ./mvnw when present (override with MVN=...).
MVN ?= $(shell [ -x ./mvnw ] && echo ./mvnw || echo mvn)

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify JDK + Maven
	@command -v java >/dev/null || { echo "java not found — install JDK 17+ (sdk install java)"; exit 1; }
	@java -version
	@command -v $(MVN) >/dev/null || { echo "maven not found — sdk install maven (or 'make setup' to bootstrap ./mvnw)"; exit 1; }
	@$(MVN) -v | head -1

setup: ## Bootstrap ./mvnw + resolve deps (idempotent)
	@command -v java >/dev/null || { echo "install JDK 17+ first (sdk install java)"; exit 1; }
	@if [ ! -x ./mvnw ] && command -v mvn >/dev/null 2>&1; then mvn -N -q wrapper:wrapper || true; fi
	$(MVN) -q dependency:go-offline

install: ## Resolve/download all dependencies
	$(MVN) -q dependency:go-offline

lint: ## Spotless format check (google-java-format)
	$(MVN) -q spotless:check

format: ## Apply Spotless (google-java-format)
	$(MVN) -q spotless:apply

test: ## Run JUnit via Surefire (ARGS forwarded: make test ARGS="-Dtest=GreeterTest")
	$(MVN) test $(ARGS)

build: clean ## Package a jar into target/
	$(MVN) -q package -DskipTests
	@ls -la target/*.jar

publish: build ## Deploy to the remote repository (distributionManagement)
	$(MVN) -q deploy -DskipTests

publish-test: build ## Install to local ~/.m2 (uploads nothing)
	$(MVN) -q install -DskipTests

clean: ## Remove build output (target/)
	-$(MVN) -q clean
	rm -rf target

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== JVM / Maven dev setup ====='
	@printf '%s\n' '[ -s "$$HOME/.sdkman/bin/sdkman-init.sh" ] && source "$$HOME/.sdkman/bin/sdkman-init.sh"'
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias mt="mvn test"' 'alias mpkg="mvn -q clean package"' 'alias mw="./mvnw"'
	@printf '%s\n' 'alias release="mvn -q clean deploy -DskipTests"'
