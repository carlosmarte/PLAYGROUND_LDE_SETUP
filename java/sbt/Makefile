# sbt — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

SBT ?= sbt

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify JDK + sbt
	@command -v java >/dev/null || { echo "java not found — install JDK 17+ (sdk install java)"; exit 1; }
	@java -version
	@command -v $(SBT) >/dev/null || { echo "sbt not found — sdk install sbt"; exit 1; }
	@grep -h sbt.version project/build.properties

setup: ## Resolve deps (sbt update) (idempotent)
	@command -v java >/dev/null || { echo "install JDK 17+ first (sdk install java)"; exit 1; }
	$(SBT) -batch update

install: ## Resolve/download all dependencies
	$(SBT) -batch update

lint: ## scalafmt format check
	$(SBT) -batch scalafmtCheckAll

format: ## Apply scalafmt to all sources
	$(SBT) -batch scalafmtAll

test: ## Run MUnit (ARGS forwarded as sbt commands: make test ARGS="'testOnly *GreeterSuite'")
	$(SBT) -batch test $(ARGS)

build: clean ## Package a jar into target/scala-3.x/
	$(SBT) -batch package
	@ls -la target/scala-*/*.jar

publish: build ## Publish to the remote repository (publishTo in build.sbt)
	$(SBT) -batch publish

publish-test: build ## Publish to local ~/.ivy2 (uploads nothing)
	$(SBT) -batch publishLocal

clean: ## Remove build output (target/, project/target/)
	-$(SBT) -batch clean
	rm -rf target project/target project/project

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== JVM / sbt dev setup ====='
	@printf '%s\n' '[ -s "$$HOME/.sdkman/bin/sdkman-init.sh" ] && source "$$HOME/.sdkman/bin/sdkman-init.sh"'
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias st="sbt -batch test"' 'alias spkg="sbt -batch clean package"' 'alias sfmt="sbt -batch scalafmtAll"'
	@printf '%s\n' 'alias release="sbt -batch clean publish"'
