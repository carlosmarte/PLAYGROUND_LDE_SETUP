# Go (golangci-lint) — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

GO ?= go
GOLANGCI ?= golangci-lint

.PHONY: help doctor setup install lint format test build publish clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain
	@command -v $(GO) >/dev/null || { echo "go not found: https://go.dev/dl/ (or 'brew install go')"; exit 1; }
	@$(GO) version
	@command -v $(GOLANGCI) >/dev/null || echo "warn: golangci-lint not found — run 'make setup'"

setup: ## Download modules + install golangci-lint (idempotent)
	@command -v $(GO) >/dev/null || { echo "go not found: https://go.dev/dl/"; exit 1; }
	$(GO) mod download
	@command -v $(GOLANGCI) >/dev/null || curl -sSfL https://raw.githubusercontent.com/golangci/golangci-lint/HEAD/install.sh | sh -s -- -b $$($(GO) env GOPATH)/bin

install: ## Download + verify deps
	$(GO) mod download
	$(GO) mod verify

lint: ## gofmt check + golangci-lint (read-only)
	@out=$$(gofmt -l .); [ -z "$$out" ] || { echo "gofmt: files need formatting (run 'make format'):"; echo "$$out"; exit 1; }
	$(GOLANGCI) run ./...

format: ## gofmt -w + golangci-lint --fix (mutating)
	gofmt -w .
	@command -v $(GOLANGCI) >/dev/null && $(GOLANGCI) run --fix ./... || true

test: ## Run go test (ARGS forwarded: make test ARGS="-run Greet -v")
	$(GO) test ./... $(ARGS)

build: clean ## Compile example binary into dist/
	$(GO) build -o dist/demo ./cmd/demo
	@ls -la dist

publish: ## Print the Go module release procedure (tag -> proxy)
	@printf '%s\n' 'Go release: git tag v0.1.0 && git push origin v0.1.0  (proxy.golang.org indexes the tag)'
	@printf '%s\n' 'Consumers:  go get example.com/demo@v0.1.0'
	@printf '%s\n' 'Binaries:   tag + goreleaser (go install github.com/goreleaser/goreleaser@latest)'

clean: ## Remove dist/ + clear test cache (module cache kept)
	rm -rf dist
	$(GO) clean -testcache

shellrc: ## Print shell config snippet (append to ~/.zshrc)
	@printf '%s\n' '# ===== Go dev setup ====='
	@printf '%s\n' 'export PATH="$$(go env GOPATH)/bin:$$PATH"'
	@printf '%s\n' 'alias gt="go test ./..."' 'alias gl="golangci-lint run"' 'alias gf="gofmt -w ."'
	@s=$${SHELL##*/}; [ "$$s" = zsh ] || [ "$$s" = bash ] || s=zsh; printf 'command -v golangci-lint >/dev/null 2>&1 && eval "$$(golangci-lint completion %s)"\n' "$$s"
