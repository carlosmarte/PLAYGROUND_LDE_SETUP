# yarn (Berry v4) — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

YARN ?= yarn

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify Node + yarn
	@command -v node >/dev/null || { echo "node not found — install Node >=18"; exit 1; }
	@node --version
	@command -v $(YARN) >/dev/null || { echo "yarn not found — run: corepack enable"; exit 1; }
	@$(YARN) --version

setup: ## Enable yarn (corepack) + install deps (idempotent)
	@command -v $(YARN) >/dev/null || corepack enable
	$(YARN) install

install: ## Install deps from yarn.lock
	@if [ -f yarn.lock ]; then $(YARN) install --immutable; else $(YARN) install; fi

lint: ## prettier --check (+ eslint if configured)
	$(YARN) prettier --check .
	@if [ -f eslint.config.mjs ]; then $(YARN) eslint .; fi

format: ## prettier --write (+ eslint --fix)
	$(YARN) prettier --write .
	@if [ -f eslint.config.mjs ]; then $(YARN) eslint . --fix; fi

test: ## Run node --test (ARGS forwarded: make test ARGS="--test-name-pattern greet")
	node --test $(ARGS)

build: clean ## Pack a publishable tarball into dist/
	@mkdir -p dist
	$(YARN) pack --out 'dist/%s-%v.tgz'
	@ls -la dist

publish: build ## Build + publish to the npm registry
	$(YARN) npm publish

publish-test: ## Dry-run pack (print what would ship; uploads nothing)
	$(YARN) pack --dry-run

clean: ## Remove build artifacts + caches (keeps node_modules)
	rm -rf dist coverage .nyc_output node_modules/.cache .turbo ./*.tgz

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Node / yarn (Berry) dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.yarn/bin:$$PATH"'
	@printf '%s\n' 'alias yi="yarn install"' 'alias ya="yarn add"' 'alias yt="node --test"'
	@printf '%s\n' "alias release=\"yarn pack --out 'dist/%s-%v.tgz' && yarn npm publish\""
	@printf '%s\n' '# Yarn Berry completions are provided via a plugin (yarn plugin import ...).'
