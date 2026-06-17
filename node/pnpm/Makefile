# pnpm — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

PNPM ?= pnpm

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify Node + pnpm
	@command -v node >/dev/null || { echo "node not found — install Node >=18"; exit 1; }
	@node --version
	@command -v $(PNPM) >/dev/null || { echo "pnpm not found — run: corepack enable && corepack prepare pnpm@latest --activate"; exit 1; }
	@$(PNPM) --version

setup: ## Enable pnpm (corepack) + install deps (idempotent)
	@command -v $(PNPM) >/dev/null || corepack enable
	$(PNPM) install

install: ## Install deps from pnpm-lock.yaml
	@if [ -f pnpm-lock.yaml ]; then $(PNPM) install --frozen-lockfile; else $(PNPM) install; fi

lint: ## prettier --check (+ eslint if configured)
	$(PNPM) exec prettier --check .
	@if [ -f eslint.config.mjs ]; then $(PNPM) exec eslint .; fi

format: ## prettier --write (+ eslint --fix)
	$(PNPM) exec prettier --write .
	@if [ -f eslint.config.mjs ]; then $(PNPM) exec eslint . --fix; fi

test: ## Run node --test (ARGS forwarded: make test ARGS="--test-name-pattern greet")
	node --test $(ARGS)

build: clean ## Pack a publishable tarball into dist/
	@mkdir -p dist
	$(PNPM) pack --pack-destination dist
	@ls -la dist

publish: build ## Build + publish to the npm registry
	$(PNPM) publish --no-git-checks

publish-test: build ## Build + dry-run publish (uploads nothing)
	$(PNPM) publish --no-git-checks --dry-run

clean: ## Remove build artifacts + caches (keeps node_modules)
	rm -rf dist coverage .nyc_output node_modules/.cache .turbo ./*.tgz

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Node / pnpm dev setup ====='
	@printf '%s\n' 'export PNPM_HOME="$$HOME/.local/share/pnpm"'
	@printf '%s\n' 'export PATH="$$PNPM_HOME:$$PATH"'
	@printf '%s\n' 'alias pi="pnpm install"' 'alias px="pnpm exec"' 'alias pt="node --test"'
	@printf '%s\n' 'alias release="pnpm pack --pack-destination dist && pnpm publish --no-git-checks"'
	@s=$${SHELL##*/}; [ "$$s" = zsh ] || [ "$$s" = bash ] || s=zsh; printf 'command -v pnpm >/dev/null 2>&1 && eval "$$(pnpm completion %s)"\n' "$$s"
