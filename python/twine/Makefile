# build + Twine — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

PYTHON ?= python3
VENV   ?= .venv
PY     := $(VENV)/bin/python
RUFF   := $(VENV)/bin/ruff

.PHONY: help doctor setup install lint format test build check publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain + credential setup
	@command -v $(PYTHON) >/dev/null || { echo "python3 not found"; exit 1; }
	@$(PYTHON) --version
	@$(PY) -m twine --version 2>/dev/null || echo "twine: not installed (run make setup)"
	@$(PY) -m build --version 2>/dev/null || echo "build: not installed (run make setup)"
	@[ -f "$$HOME/.pypirc" ] && echo "creds: ~/.pypirc present" \
	  || { [ -n "$$TWINE_PASSWORD" ] && echo "creds: TWINE_PASSWORD is set" \
	  || echo "creds: none found (keyring, ~/.pypirc or TWINE_* — see .pypirc.example)"; }

setup: ## Create .venv and install the project + build/twine tooling (idempotent)
	@[ -x "$(PY)" ] || $(PYTHON) -m venv $(VENV)
	$(PY) -m pip install --upgrade pip
	$(PY) -m pip install -e ".[dev]"

install: ## Reinstall the project + dev deps (editable)
	$(PY) -m pip install -e ".[dev]"

lint: ## ruff check + format check
	$(RUFF) check .
	$(RUFF) format --check .

format: ## ruff format + safe fixes
	$(RUFF) format .
	$(RUFF) check --fix .

test: ## Run pytest (ARGS forwarded: make test ARGS="-k smoke")
	$(PY) -m pytest $(ARGS)

build: clean ## Build sdist + wheel with `python -m build`
	$(PY) -m build
	@ls -la dist

check: ## Validate dist/* metadata + README rendering (twine check --strict)
	@ls dist/* >/dev/null 2>&1 || { echo "dist/ is empty — run make build first"; exit 1; }
	$(PY) -m twine check --strict dist/*

publish: build ## Build, check, then upload to PyPI
	$(PY) -m twine check --strict dist/*
	$(PY) -m twine upload dist/*

publish-test: build ## Build, check, then upload to TestPyPI
	$(PY) -m twine check --strict dist/*
	$(PY) -m twine upload --repository testpypi dist/*

clean: ## Remove build artifacts + caches (keeps .venv)
	rm -rf dist build ./*.egg-info src/*.egg-info .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov
	find . -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Python / build + Twine dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'export TWINE_NON_INTERACTIVE=1   # fail loudly instead of prompting'
	@printf '%s\n' 'alias act="source .venv/bin/activate"'
	@printf '%s\n' 'alias tcheck="twine check --strict dist/*"'
	@printf '%s\n' 'alias release="rm -rf dist && python -m build && twine check --strict dist/* && twine upload dist/*"'
	@printf '%s\n' 'alias release-test="rm -rf dist && python -m build && twine upload --repository testpypi dist/*"'
	@printf '%s\n' '# Store the token in your keychain instead of a file:'
	@printf '%s\n' '#   keyring set https://upload.pypi.org/legacy/ __token__'
	@s=$${SHELL##*/}; [ "$$s" = zsh ] || [ "$$s" = bash ] || s=zsh; printf 'command -v pip >/dev/null 2>&1 && eval "$$(pip completion --%s)"\n' "$$s"
