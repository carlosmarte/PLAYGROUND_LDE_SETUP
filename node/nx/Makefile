# Nx — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

NPM ?= npm
NX  ?= node_modules/.bin/nx

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify Node + npm + Nx
	@command -v node >/dev/null || { echo "node not found — install Node >=18"; exit 1; }
	@node --version
	@command -v $(NPM) >/dev/null || { echo "npm not found — it ships with Node"; exit 1; }
	@[ -x $(NX) ] && $(NX) --version || echo "nx: not installed (run make setup)"

setup: ## npm install (brings in nx + prettier) (idempotent)
	$(NPM) install

install: ## Install deps from package-lock.json (npm ci) or npm install
	@if [ -f package-lock.json ]; then $(NPM) ci; else $(NPM) install; fi

lint: ## nx format:check (Prettier, built-in)
	$(NX) format:check --all

format: ## nx format:write (Prettier, built-in)
	$(NX) format:write --all

test: ## nx test demo (ARGS forwarded: make test ARGS="--test-name-pattern greet")
	$(NX) test demo $(ARGS)

build: clean ## nx build demo (packs a tarball into dist/)
	$(NX) build demo
	@ls -la dist

publish: build ## Build + publish to the npm registry
	$(NPM) publish

publish-test: build ## Build + dry-run publish (uploads nothing)
	$(NPM) publish --dry-run

clean: ## Remove build artifacts + reset Nx cache (keeps node_modules)
	rm -rf dist coverage .nyc_output ./*.tgz
	@[ -x $(NX) ] && $(NX) reset >/dev/null 2>&1 || true

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Node / Nx dev setup ====='
	@printf '%s\n' 'export PATH="$$(npm prefix -g 2>/dev/null)/bin:$$PATH"'
	@printf '%s\n' 'alias nxt="npx nx test demo"' 'alias nxb="npx nx build demo"' 'alias nxg="npx nx graph"'
	@printf '%s\n' 'alias release="npx nx build demo && npm publish"'
	@printf '%s\n' '# Nx ships an editor/CLI plugin rather than a shell-completion eval.'
