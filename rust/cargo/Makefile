# Rust (standard cargo toolchain) — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

CARGO ?= cargo

.PHONY: help doctor setup install lint format test build publish clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain
	@command -v $(CARGO) >/dev/null || { echo "cargo not found: https://rustup.rs"; exit 1; }
	@$(CARGO) --version
	@rustc --version

setup: ## Fetch deps (+ ensure rustfmt/clippy); idempotent
	@command -v $(CARGO) >/dev/null || { echo "cargo not found: https://rustup.rs"; exit 1; }
	@$(CARGO) fmt --version    >/dev/null 2>&1 || rustup component add rustfmt
	@$(CARGO) clippy --version >/dev/null 2>&1 || rustup component add clippy
	$(CARGO) fetch

install: ## Fetch deps honoring Cargo.lock (reproducible)
	$(CARGO) fetch --locked

lint: ## rustfmt check + clippy (read-only)
	$(CARGO) fmt --all -- --check
	$(CARGO) clippy --all-targets -- -D warnings

format: ## cargo fmt (mutating)
	$(CARGO) fmt --all

test: ## Run cargo test (ARGS forwarded: make test ARGS="greet -- --nocapture")
	$(CARGO) test $(ARGS)

build: clean ## Compile release binary into dist/
	$(CARGO) build --release
	@mkdir -p dist && cp target/release/demo dist/demo
	@ls -la dist

publish: ## Dry-run publish + print the crates.io release procedure
	$(CARGO) publish --dry-run --allow-dirty || true
	@printf '%s\n' 'crates.io release: bump Cargo.toml, then: git tag v0.1.0 && git push origin v0.1.0'
	@printf '%s\n' 'CI publishes on the tag via Trusted Publishing (OIDC, no stored token)'
	@printf '%s\n' 'Manual fallback:   CARGO_REGISTRY_TOKEN=... cargo publish   (token from env)'

clean: ## Remove dist/ + cargo clean (registry cache kept)
	rm -rf dist
	$(CARGO) clean

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Rust dev setup ====='
	@printf '%s\n' 'export PATH="$$HOME/.cargo/bin:$$PATH"'
	@printf '%s\n' 'alias ct="cargo test"' 'alias cb="cargo build"' 'alias cl="cargo clippy --all-targets -- -D warnings"'
	@printf '%s\n' 'alias cf="cargo fmt --all"' 'alias cr="cargo run"'
