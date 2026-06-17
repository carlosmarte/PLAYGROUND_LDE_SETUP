# Poetry — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL; recipes are single-line
# or independent lines, so no cross-line shell state is assumed.
.DEFAULT_GOAL := help
SHELL := bash

PYTHON ?= python3
POETRY ?= poetry
export POETRY_VIRTUALENVS_IN_PROJECT := true

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain
	@command -v $(POETRY) >/dev/null || { echo "poetry not found: curl -sSL https://install.python-poetry.org | python3 -"; exit 1; }
	@$(POETRY) --version
	@$(PYTHON) --version

setup: ## Install Poetry config + all deps (idempotent)
	@command -v $(POETRY) >/dev/null || curl -sSL https://install.python-poetry.org | $(PYTHON) -
	$(POETRY) config virtualenvs.in-project true --local
	$(POETRY) install --with dev

install: ## Sync dependencies to the lockfile
	$(POETRY) install --with dev --sync

lint: ## ruff check + format check
	$(POETRY) run ruff check .
	$(POETRY) run ruff format --check .

format: ## ruff format + safe fixes
	$(POETRY) run ruff format .
	$(POETRY) run ruff check --fix .

test: ## Run pytest (ARGS forwarded: make test ARGS="-k smoke")
	$(POETRY) run pytest $(ARGS)

build: clean ## Build sdist + wheel
	$(POETRY) build
	@ls -la dist

publish: build ## Build + upload to PyPI via twine
	$(POETRY) run twine check dist/*
	$(POETRY) run twine upload dist/*

publish-test: build ## Build + upload to TestPyPI via twine
	$(POETRY) run twine check dist/*
	$(POETRY) run twine upload --repository testpypi dist/*

clean: ## Remove build artifacts + caches
	rm -rf dist build ./*.egg-info src/*.egg-info .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov
	find . -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Python / Poetry dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'export POETRY_VIRTUALENVS_IN_PROJECT=true'
	@printf '%s\n' 'alias po="poetry"' 'alias por="poetry run"' 'alias pos="poetry shell"'
	@printf '%s\n' 'alias poi="poetry install --with dev"'
	@printf '%s\n' 'alias release="poetry build && twine upload dist/*"'
	@s=$${SHELL##*/}; [ "$$s" = zsh ] || [ "$$s" = bash ] || s=zsh; printf 'command -v poetry >/dev/null 2>&1 && eval "$$(poetry completions %s)"\n' "$$s"
