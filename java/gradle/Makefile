# Gradle — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

# Prefer the project wrapper ./gradlew when present (override with GRADLE=...).
GRADLE ?= $(shell [ -x ./gradlew ] && echo ./gradlew || echo gradle)

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify JDK + Gradle
	@command -v java >/dev/null || { echo "java not found — install JDK 17+ (sdk install java)"; exit 1; }
	@java -version
	@command -v $(GRADLE) >/dev/null || { echo "gradle not found — sdk install gradle (or 'make setup' to bootstrap ./gradlew)"; exit 1; }
	@$(GRADLE) --version | awk '/^Gradle/{print; exit}'

setup: ## Bootstrap ./gradlew + resolve deps (idempotent)
	@command -v java >/dev/null || { echo "install JDK 17+ first (sdk install java)"; exit 1; }
	@if [ ! -x ./gradlew ] && command -v gradle >/dev/null 2>&1; then gradle --console=plain --quiet wrapper || true; fi
	$(GRADLE) --console=plain --quiet dependencies >/dev/null

install: ## Resolve/download all dependencies
	$(GRADLE) --console=plain --quiet dependencies >/dev/null

lint: ## Spotless format check (google-java-format)
	$(GRADLE) --console=plain spotlessCheck

format: ## Apply Spotless (google-java-format)
	$(GRADLE) --console=plain spotlessApply

test: ## Run JUnit (ARGS forwarded: make test ARGS="--tests '*greetNamed'")
	$(GRADLE) --console=plain test $(ARGS)

build: clean ## Assemble a jar into build/libs/
	$(GRADLE) --console=plain assemble
	@ls -la build/libs/*.jar

publish: build ## Publish to the remote repository (build.gradle.kts)
	$(GRADLE) --console=plain publish

publish-test: build ## Publish to local ~/.m2 (uploads nothing)
	$(GRADLE) --console=plain publishToMavenLocal

clean: ## Remove build output (build/, .gradle/)
	-$(GRADLE) --console=plain --quiet clean
	rm -rf build .gradle

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== JVM / Gradle dev setup ====='
	@printf '%s\n' '[ -s "$$HOME/.sdkman/bin/sdkman-init.sh" ] && source "$$HOME/.sdkman/bin/sdkman-init.sh"'
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias gw="./gradlew"' 'alias gt="./gradlew test"' 'alias gb="./gradlew clean assemble"'
	@printf '%s\n' 'alias release="./gradlew clean publish"'
