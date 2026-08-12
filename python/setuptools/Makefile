# setuptools — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

PYTHON ?= python3
VENV   ?= .venv
PY     := $(VENV)/bin/python
RUFF   := $(VENV)/bin/ruff
# Set to 1 to compile the optional C extension (see setup.py).
DEMO_BUILD_EXT ?=

.PHONY: help doctor setup install ext lint format test build publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain
	@command -v $(PYTHON) >/dev/null || { echo "python3 not found"; exit 1; }
	@$(PYTHON) --version
	@$(PYTHON) -c 'import setuptools; print("setuptools", setuptools.__version__)' 2>/dev/null || echo "setuptools: not in $(PYTHON) (pip install setuptools)"
	@command -v cc >/dev/null && cc --version | head -1 || echo "cc: not found (needed only for the C extension)"
	@[ -x "$(PY)" ] && echo "venv: $(VENV)" || echo "venv: not created (run make setup)"

setup: ## Create .venv and install the project + dev tools (editable, idempotent)
	@[ -x "$(PY)" ] || $(PYTHON) -m venv $(VENV)
	$(PY) -m pip install --upgrade pip setuptools build twine
	DEMO_BUILD_EXT=$(DEMO_BUILD_EXT) $(PY) -m pip install -e ".[dev]"

install: ## Reinstall the project + dev deps (editable)
	DEMO_BUILD_EXT=$(DEMO_BUILD_EXT) $(PY) -m pip install -e ".[dev]"

ext: ## Compile the optional C extension in place (DEMO_BUILD_EXT is forced on)
	DEMO_BUILD_EXT=1 $(PY) setup.py build_ext --inplace
	@$(PY) -c 'import demo_setuptools as d; print("C extension:", d.HAS_C_EXTENSION)'

lint: ## ruff check + format check
	$(RUFF) check .
	$(RUFF) format --check .

format: ## ruff format + safe fixes
	$(RUFF) format .
	$(RUFF) check --fix .

test: ## Run pytest (ARGS forwarded: make test ARGS="-k smoke")
	$(PY) -m pytest $(ARGS)

build: clean ## Build sdist + wheel (DEMO_BUILD_EXT=1 to include the C extension)
	DEMO_BUILD_EXT=$(DEMO_BUILD_EXT) $(PY) -m build
	@ls -la dist

publish: build ## Build + upload to PyPI via twine
	$(PY) -m twine check dist/*
	$(PY) -m twine upload dist/*

publish-test: build ## Build + upload to TestPyPI via twine
	$(PY) -m twine check dist/*
	$(PY) -m twine upload --repository testpypi dist/*

clean: ## Remove build artifacts, compiled extensions + caches (keeps .venv)
	rm -rf dist build ./*.egg-info src/*.egg-info .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov
	find src -name '*.so' -o -name '*.pyd' | xargs rm -f 2>/dev/null || true
	find . -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Python / setuptools dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias venv="python3 -m venv .venv && source .venv/bin/activate"'
	@printf '%s\n' 'alias act="source .venv/bin/activate"'
	@printf '%s\n' 'alias ext="python setup.py build_ext --inplace"'
	@printf '%s\n' 'alias release="rm -rf dist && python -m build && twine upload dist/*"'
	@printf '%s\n' '# macOS: xcode-select --install  |  Debian/Ubuntu: apt install build-essential python3-dev'
	@s=$${SHELL##*/}; [ "$$s" = zsh ] || [ "$$s" = bash ] || s=zsh; printf 'command -v pip >/dev/null 2>&1 && eval "$$(pip completion --%s)"\n' "$$s"
