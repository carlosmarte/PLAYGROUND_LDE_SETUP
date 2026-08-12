# Flit — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

PYTHON ?= python3
VENV   ?= .venv
PY     := $(VENV)/bin/python
RUFF   := $(VENV)/bin/ruff
FLIT   ?= flit
# Prefer a flit on PATH (pipx/uv install), else the one inside the venv.
FLIT_BIN = $$(command -v $(FLIT) 2>/dev/null || echo $(VENV)/bin/flit)

.PHONY: help doctor setup install lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain
	@command -v $(PYTHON) >/dev/null || { echo "python3 not found"; exit 1; }
	@$(PYTHON) --version
	@command -v $(FLIT) >/dev/null || [ -x "$(VENV)/bin/flit" ] || { echo "flit not found: pipx install flit"; exit 1; }
	@$(FLIT_BIN) --version
	@[ -x "$(PY)" ] && echo "venv: $(VENV)" || echo "venv: not created (run make setup)"

setup: ## Install flit, create .venv, symlink-install the project + dev deps
	@[ -x "$(PY)" ] || $(PYTHON) -m venv $(VENV)
	@command -v $(FLIT) >/dev/null || { command -v pipx >/dev/null && pipx install flit; } || $(PY) -m pip install --upgrade flit
	$(FLIT_BIN) install --python $(PY) --symlink --deps develop

install: ## Re-install the project + dev deps into .venv (symlinked)
	$(FLIT_BIN) install --python $(PY) --symlink --deps develop

lint: ## ruff check + format check
	$(RUFF) check .
	$(RUFF) format --check .

format: ## ruff format + safe fixes
	$(RUFF) format .
	$(RUFF) check --fix .

test: ## Run pytest (ARGS forwarded: make test ARGS="-k smoke")
	$(PY) -m pytest $(ARGS)

build: clean ## Build sdist + wheel with flit
	$(FLIT_BIN) build
	@ls -la dist

publish: build ## Build + upload to PyPI (flit publish)
	$(FLIT_BIN) publish

publish-test: build ## Build + upload to TestPyPI (needs a [testpypi] section in ~/.pypirc)
	$(FLIT_BIN) publish --repository testpypi

clean: ## Remove build artifacts + caches (keeps .venv)
	rm -rf dist build ./*.egg-info src/*.egg-info .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov
	find . -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Python / Flit dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias act="source .venv/bin/activate"'
	@printf '%s\n' 'alias fi="flit install --symlink --deps develop"'
	@printf '%s\n' 'alias fb="flit build"'
	@printf '%s\n' 'alias release="flit publish"'
	@printf '%s\n' 'alias release-test="flit publish --repository testpypi"'
	@printf '%s\n' '# flit ships no completion script; nothing to source.'
