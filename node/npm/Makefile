# npm — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

NPM ?= npm

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify Node + npm
	@command -v node >/dev/null || { echo "node not found — install Node >=18"; exit 1; }
	@node --version
	@command -v $(NPM) >/dev/null || { echo "npm not found — it ships with Node"; exit 1; }
	@$(NPM) --version

setup: ## npm install (idempotent)
	$(NPM) install

install: ## Install deps from package-lock.json (npm ci) or npm install
	@if [ -f package-lock.json ]; then $(NPM) ci; else $(NPM) install; fi

lint: ## prettier --check (+ eslint if configured)
	npx prettier --check .
	@if [ -f eslint.config.mjs ]; then npx eslint .; fi

format: ## prettier --write (+ eslint --fix)
	npx prettier --write .
	@if [ -f eslint.config.mjs ]; then npx eslint . --fix; fi

test: ## Run node --test (ARGS forwarded: make test ARGS="--test-name-pattern greet")
	node --test $(ARGS)

build: clean ## Pack a publishable tarball into dist/
	@mkdir -p dist
	$(NPM) pack --pack-destination dist
	@ls -la dist

publish: build ## Build + publish to the npm registry
	$(NPM) publish

publish-test: build ## Build + dry-run publish (uploads nothing)
	$(NPM) publish --dry-run

clean: ## Remove build artifacts + caches (keeps node_modules)
	rm -rf dist coverage .nyc_output node_modules/.cache .turbo ./*.tgz

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Node / npm dev setup ====='
	@printf '%s\n' 'export PATH="$$(npm prefix -g 2>/dev/null)/bin:$$PATH"'
	@printf '%s\n' 'alias ni="npm install"' 'alias nci="npm ci"' 'alias nt="node --test"'
	@printf '%s\n' 'alias release="npm publish"'
	@printf 'command -v npm >/dev/null 2>&1 && eval "$$(npm completion)"\n'
