# pipx — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
#
# pipx manages CLI apps, not project libraries. Lint/build/publish run as pipx apps or
# `pipx run`; pytest is injected into the project's editable pipx venv (see setup).
.DEFAULT_GOAL := help
SHELL := bash

PYTHON ?= python3
PIPX   ?= pipx
APP    ?= demo-pipx

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain
	@command -v $(PIPX) >/dev/null || { echo "pipx not found: $(PYTHON) -m pip install --user pipx && $(PYTHON) -m pipx ensurepath"; exit 1; }
	@$(PIPX) --version
	@$(PIPX) list --short || true

setup: ## Install pipx tools + project (idempotent)
	@command -v $(PIPX) >/dev/null || { $(PYTHON) -m pip install --user pipx && $(PYTHON) -m pipx ensurepath; }
	$(PIPX) install --force ruff
	$(PIPX) install --force --editable .
	$(PIPX) inject --include-apps $(APP) pytest

install: ## Refresh project install + injected pytest
	$(PIPX) install --force --editable .
	$(PIPX) inject --include-apps $(APP) pytest
	@command -v ruff >/dev/null 2>&1 || $(PIPX) install ruff

lint: ## ruff check + format check
	@if command -v ruff >/dev/null 2>&1; then ruff check . && ruff format --check .; else $(PIPX) run ruff check . && $(PIPX) run ruff format --check .; fi

format: ## ruff format + safe fixes
	@if command -v ruff >/dev/null 2>&1; then ruff format . && ruff check --fix .; else $(PIPX) run ruff format . && $(PIPX) run ruff check --fix .; fi

test: ## Run pytest from the project pipx venv (ARGS forwarded)
	@command -v pytest >/dev/null || { echo "run 'make setup' first (injects pytest)"; exit 1; }
	pytest $(ARGS)

build: clean ## Build sdist + wheel (pipx run build)
	$(PIPX) run build
	@ls -la dist

publish: build ## Build + upload to PyPI via twine (pipx run)
	$(PIPX) run twine check dist/*
	$(PIPX) run twine upload dist/*

publish-test: build ## Build + upload to TestPyPI via twine (pipx run)
	$(PIPX) run twine check dist/*
	$(PIPX) run twine upload --repository testpypi dist/*

clean: ## Remove build artifacts + caches (keeps pipx apps)
	rm -rf dist build ./*.egg-info src/*.egg-info .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov
	find . -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Python / pipx dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias pxi="pipx install"' 'alias pxr="pipx run"' 'alias pxu="pipx upgrade-all"'
	@printf '%s\n' 'alias release="rm -rf dist && pipx run build && pipx run twine upload dist/*"'
	@printf '%s\n' 'command -v register-python-argcomplete >/dev/null 2>&1 && eval "$$(register-python-argcomplete pipx)"'
