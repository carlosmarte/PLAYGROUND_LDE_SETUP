# Hatch — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

HATCH ?= hatch

.PHONY: help doctor setup install lint format test matrix version build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain
	@command -v $(HATCH) >/dev/null || { echo "hatch not found: pipx install hatch (or uv tool install hatch)"; exit 1; }
	@$(HATCH) --version

setup: ## Install hatch + create the project env (idempotent)
	@command -v $(HATCH) >/dev/null || { command -v pipx >/dev/null && pipx install hatch; } || { command -v uv >/dev/null && uv tool install hatch; } || python3 -m pip install --user hatch
	@command -v $(HATCH) >/dev/null || { echo "hatch installed but not on PATH — add \$$HOME/.local/bin"; exit 1; }
	$(HATCH) env create

install: ## Create/sync the default environment
	$(HATCH) env create

lint: ## ruff check + format check (hatch fmt --check)
	$(HATCH) fmt --check

format: ## ruff format + safe fixes (hatch fmt)
	$(HATCH) fmt

test: ## Run tests (ARGS forwarded: make test ARGS="-k smoke")
	$(HATCH) test $(ARGS)

matrix: ## Run tests on every Python in the hatch-test matrix
	$(HATCH) test --all

version: ## Show version (ARGS bumps it: make version ARGS=minor)
	$(HATCH) version $(ARGS)

build: clean ## Build sdist + wheel
	$(HATCH) build
	@ls -la dist

publish: build ## Build + upload to PyPI
	$(HATCH) publish

publish-test: build ## Build + upload to TestPyPI
	$(HATCH) publish -r test

clean: ## Remove build artifacts + caches
	rm -rf dist build ./*.egg-info src/*.egg-info .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov
	find . -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Python / Hatch dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias ht="hatch test"' 'alias hr="hatch run"' 'alias hs="hatch shell"'
	@printf '%s\n' 'alias hfmt="hatch fmt"' 'alias hb="hatch build"'
	@printf '%s\n' 'alias release="hatch build && hatch publish"'
	@s=$${SHELL##*/}; [ "$$s" = zsh ] || [ "$$s" = bash ] || s=zsh; printf 'command -v hatch >/dev/null 2>&1 && eval "$$(_HATCH_COMPLETE=%s_source hatch)"\n' "$$s"
