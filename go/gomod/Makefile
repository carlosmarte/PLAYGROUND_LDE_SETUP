# Go (standard toolchain) — standalone Makefile.
# Every recipe is inlined; this file never calls .bin/*. The two interfaces are
# independent on purpose (see ../README.md "standalone contract").
# Portable to GNU Make 3.81 (macOS default) — no .ONESHELL.
.DEFAULT_GOAL := help
SHELL := bash

GO ?= go

.PHONY: help doctor setup install lint format test build publish clean shellrc

help: ## List targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}'

doctor: ## Verify the toolchain
	@command -v $(GO) >/dev/null || { echo "go not found: https://go.dev/dl/ (or 'brew install go')"; exit 1; }
	@$(GO) version

setup: ## Download modules (idempotent)
	@command -v $(GO) >/dev/null || { echo "go not found: https://go.dev/dl/"; exit 1; }
	$(GO) mod download

install: ## Download + verify deps
	$(GO) mod download
	$(GO) mod verify

lint: ## gofmt check + go vet (read-only)
	@out=$$(gofmt -l .); [ -z "$$out" ] || { echo "gofmt: files need formatting (run 'make format'):"; echo "$$out"; exit 1; }
	$(GO) vet ./...

format: ## gofmt -w (mutating)
	gofmt -w .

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
	@printf '%s\n' 'alias gt="go test ./..."' 'alias gb="go build ./..."' 'alias gv="go vet ./..."'
	@printf '%s\n' 'alias gf="gofmt -w ."' 'alias gmt="go mod tidy"'
