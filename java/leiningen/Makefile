# Leiningen — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

LEIN ?= lein

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify JDK + Leiningen
	@command -v java >/dev/null || { echo "java not found — install JDK 17+ (sdk install java)"; exit 1; }
	@java -version
	@command -v $(LEIN) >/dev/null || { echo "leiningen not found — sdk install leiningen"; exit 1; }
	@$(LEIN) version

setup: ## Resolve deps (lein deps) (idempotent)
	@command -v java >/dev/null || { echo "install JDK 17+ first (sdk install java)"; exit 1; }
	$(LEIN) deps

install: ## Resolve/download all dependencies
	$(LEIN) deps

lint: ## cljfmt format check
	$(LEIN) cljfmt check

format: ## Apply cljfmt fixes
	$(LEIN) cljfmt fix

test: ## Run clojure.test (ARGS forwarded: make test ARGS=":only demo-leiningen.core-test")
	$(LEIN) test $(ARGS)

build: clean ## Package a jar into target/
	$(LEIN) jar
	@ls -la target/*.jar

publish: build ## Deploy to the remote repository (:deploy-repositories)
	$(LEIN) deploy github

publish-test: build ## Install to local ~/.m2 (uploads nothing)
	$(LEIN) install

clean: ## Remove build output (target/, pom.xml)
	-$(LEIN) clean
	rm -rf target pom.xml

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== JVM / Leiningen dev setup ====='
	@printf '%s\n' '[ -s "$$HOME/.sdkman/bin/sdkman-init.sh" ] && source "$$HOME/.sdkman/bin/sdkman-init.sh"'
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias lt="lein test"' 'alias lj="lein clean && lein jar"' 'alias lfmt="lein cljfmt fix"'
	@printf '%s\n' 'alias release="lein deploy github"'
