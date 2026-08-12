# python-semantic-release — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

PYTHON ?= python3
VENV   ?= .venv
PY     := $(VENV)/bin/python
RUFF   := $(VENV)/bin/ruff
PSR    := $(VENV)/bin/semantic-release

.PHONY: help doctor setup install lint format test build version changelog release dry-run vcs-publish publish publish-test clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain + release preconditions
	@command -v $(PYTHON) >/dev/null || { echo "python3 not found"; exit 1; }
	@$(PYTHON) --version
	@command -v git >/dev/null || { echo "git not found (semantic-release reads the commit history)"; exit 1; }
	@git rev-parse --is-inside-work-tree >/dev/null 2>&1 && echo "git: repository detected" || echo "git: NOT a repository — semantic-release cannot run"
	@[ -x "$(PSR)" ] && $(PSR) --version || echo "semantic-release: not installed (run make setup)"
	@[ -n "$$GH_TOKEN$$GITHUB_TOKEN" ] && echo "token: GH_TOKEN/GITHUB_TOKEN is set" || echo "token: none (needed only to push releases to GitHub)"

setup: ## Create .venv and install the project + release tooling (idempotent)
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

build: clean ## Build sdist + wheel
	$(PY) -m build
	@ls -la dist

version: ## Print the version the commit history implies (changes nothing)
	@$(PSR) version --print || echo "no release-worthy commits since the last tag"

changelog: ## Regenerate CHANGELOG.md from the commit history
	$(PSR) changelog

dry-run: ## Show exactly what a release would do (--noop, touches nothing)
	PATH="$(CURDIR)/$(VENV)/bin:$$PATH" $(PSR) --noop version

release: ## Bump version + changelog, commit, tag, push, create the VCS release
	PATH="$(CURDIR)/$(VENV)/bin:$$PATH" $(PSR) version $(ARGS)

vcs-publish: ## Attach dist/* to the existing GitHub release (semantic-release publish)
	$(PSR) publish

publish: build ## Build + upload to PyPI via twine (what CI does after a release)
	$(PY) -m twine check --strict dist/*
	$(PY) -m twine upload dist/*

publish-test: build ## Build + upload to TestPyPI via twine
	$(PY) -m twine check --strict dist/*
	$(PY) -m twine upload --repository testpypi dist/*

clean: ## Remove build artifacts + caches (keeps .venv)
	rm -rf dist build ./*.egg-info src/*.egg-info .pytest_cache .ruff_cache .mypy_cache .coverage htmlcov
	find . -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Python / python-semantic-release dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.local/bin:$$PATH"'
	@printf '%s\n' 'alias act="source .venv/bin/activate"'
	@printf '%s\n' 'alias srnext="semantic-release version --print"'
	@printf '%s\n' 'alias srdry="semantic-release --noop version"'
	@printf '%s\n' 'alias srrelease="semantic-release version"'
	@printf '%s\n' '# conventional-commit helpers'
	@printf '%s\n' 'cfeat(){ git commit -m "feat: $$*"; }'
	@printf '%s\n' 'cfix(){  git commit -m "fix: $$*"; }'
	@printf '%s\n' 'cbreak(){ git commit -m "feat!: $$*" -m "BREAKING CHANGE: $$*"; }'
	@s=$${SHELL##*/}; [ "$$s" = zsh ] || [ "$$s" = bash ] || s=zsh; printf 'command -v semantic-release >/dev/null 2>&1 && eval "$$(_SEMANTIC_RELEASE_COMPLETE=%s_source semantic-release)"\n' "$$s"
