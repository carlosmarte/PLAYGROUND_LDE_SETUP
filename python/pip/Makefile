# pip + pip-tools — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

PYTHON ?= python3
VENV   ?= .venv
PY     := $(VENV)/bin/python
RUFF   := $(VENV)/bin/ruff

.PHONY: help doctor setup install lock lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain
	@command -v $(PYTHON) >/dev/null || { echo "python3 not found"; exit 1; }
	@$(PYTHON) --version
	@$(PYTHON) -m pip --version
	@[ -x "$(PY)" ] && echo "venv: $(VENV)" || echo "venv: not created (run make setup)"

setup: ## Create .venv, upgrade pip, install project + dev tools (idempotent)
	@[ -x "$(PY)" ] || $(PYTHON) -m venv $(VENV)
	$(PY) -m pip install --upgrade pip
	$(PY) -m pip install --upgrade pip-tools build twine
	$(PY) -m pip install -e ".[dev]"

install: ## Install deps (pip-sync requirements.txt if present, else editable [dev])
	@if [ -f requirements.txt ]; then $(PY) -m piptools sync requirements.txt && $(PY) -m pip install -e . --no-deps; else $(PY) -m pip install -e ".[dev]"; fi

lock: ## Pin deps into requirements.txt (pip-compile)
	$(PY) -m piptools compile --extra dev --output-file requirements.txt pyproject.toml

lint: ## ruff check + format check
	$(RUFF) check .
	$(RUFF) format --check .

format: ## ruff format + safe fixes
	$(RUFF) format .
	$(RUFF) check --fix .

test: ## Run pytest (ARGS forwarded: make test ARGS="-k smoke")
	$(PY) -m pytest $(ARGS)

build: clean ## Build sdist + wheel
	$(PY) -m build
	@ls -la dist

publish: build ## Build + upload to PyPI via twine
	$(PY) -m twine check dist/*
	$(PY) -m twine upload dist/*

publish-test: build ## Build + upload to TestPyPI via twine
	$(PY) -m twine check dist/*
	$(PY) -m twine upload --repository testpypi dist/*

clean: ## Remove build artifacts + caches (keeps .venv)
	rm -rf dist build ./*.egg-info src/*.egg-info .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov
	find . -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Python / pip + pip-tools dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias venv="python3 -m venv .venv && source .venv/bin/activate"'
	@printf '%s\n' 'alias act="source .venv/bin/activate"'
	@printf '%s\n' 'alias pipup="python -m pip install --upgrade pip"'
	@printf '%s\n' 'alias release="rm -rf dist && python -m build && twine upload dist/*"'
	@s=$${SHELL##*/}; [ "$$s" = zsh ] || [ "$$s" = bash ] || s=zsh; printf 'command -v pip >/dev/null 2>&1 && eval "$$(pip completion --%s)"\n' "$$s"
