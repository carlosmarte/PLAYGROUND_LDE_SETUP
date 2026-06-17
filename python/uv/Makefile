# uv — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

UV ?= uv

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain
	@command -v $(UV) >/dev/null || { echo "uv not found: curl -LsSf https://astral.sh/uv/install.sh | sh"; exit 1; }
	@$(UV) --version

setup: ## Install uv + sync env (idempotent)
	@command -v $(UV) >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | sh
	$(UV) sync

install: ## Sync deps from pyproject/uv.lock
	$(UV) sync

lint: ## ruff check + format check
	$(UV) run ruff check .
	$(UV) run ruff format --check .

format: ## ruff format + safe fixes
	$(UV) run ruff format .
	$(UV) run ruff check --fix .

test: ## Run pytest (ARGS forwarded: make test ARGS="-k smoke")
	$(UV) run pytest $(ARGS)

build: clean ## Build sdist + wheel
	$(UV) build
	@ls -la dist

publish: build ## Build + upload to PyPI via twine (uvx)
	$(UV) tool run twine check dist/*
	$(UV) tool run twine upload dist/*

publish-test: build ## Build + upload to TestPyPI via twine (uvx)
	$(UV) tool run twine check dist/*
	$(UV) tool run twine upload --repository testpypi dist/*

clean: ## Remove build artifacts + caches
	rm -rf dist build ./*.egg-info src/*.egg-info .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov
	find . -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Python / uv dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$HOME/.cargo/bin:$$PATH"'
	@printf '%s\n' 'alias uvi="uv pip install"' 'alias uvr="uv run"' 'alias uvs="uv pip sync"'
	@printf '%s\n' 'alias venv="uv venv && source .venv/bin/activate"'
	@printf '%s\n' 'alias release="uv build && uvx twine upload dist/*"'
	@s=$${SHELL##*/}; [ "$$s" = zsh ] || [ "$$s" = bash ] || s=zsh; printf 'command -v uv >/dev/null 2>&1 && eval "$$(uv generate-shell-completion %s)"\n' "$$s"
