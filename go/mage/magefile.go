//go:build mage

// Mage build file (Go-native task runner) — standalone surface.
// Every target is inlined; this file never calls .bin/*. The two interfaces are
// independent on purpose (see ../README.md "standalone contract").
// Run `mage -l` to list targets. Install: go install github.com/magefile/mage@latest
//
// Uses only the standard library (no mage/sh import) so the example stays
// dependency-free and green out of the box.
package main

import (
	"fmt"
	"os"
	"os/exec"
	"strings"
)

func goBin() string { return env("GO", "go") }

func env(key, def string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return def
}

// run streams a command's output and returns its error.
func run(name string, args ...string) error {
	cmd := exec.Command(name, args...)
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	return cmd.Run()
}

// capture returns a command's trimmed stdout.
func capture(name string, args ...string) (string, error) {
	out, err := exec.Command(name, args...).Output()
	return strings.TrimSpace(string(out)), err
}

// Doctor verifies the toolchain.
func Doctor() error {
	if _, err := exec.LookPath(goBin()); err != nil {
		return fmt.Errorf("go not found: https://go.dev/dl/ (or 'brew install go')")
	}
	return run(goBin(), "version")
}

// Setup downloads module dependencies (idempotent).
func Setup() error { return run(goBin(), "mod", "download") }

// Install downloads + verifies module dependencies.
func Install() error {
	if err := run(goBin(), "mod", "download"); err != nil {
		return err
	}
	return run(goBin(), "mod", "verify")
}

// Lint runs a gofmt format check + go vet (read-only).
func Lint() error {
	bad, err := capture("gofmt", "-l", ".")
	if err != nil {
		return err
	}
	if bad != "" {
		return fmt.Errorf("gofmt: files need formatting (run 'mage format'):\n%s", bad)
	}
	return run(goBin(), "vet", "./...")
}

// Format rewrites sources to canonical Go style with gofmt (mutating).
func Format() error { return run("gofmt", "-w", ".") }

// Test runs the Go test suite.
func Test() error { return run(goBin(), "test", "./...") }

// Build compiles the example binary into dist/.
func Build() error {
	if err := Clean(); err != nil {
		return err
	}
	if err := run(goBin(), "build", "-o", "dist/demo", "./cmd/demo"); err != nil {
		return err
	}
	return run("ls", "-la", "dist")
}

// Publish prints the Go module release procedure (tag -> proxy).
func Publish() error {
	fmt.Println("Go release: git tag v0.1.0 && git push origin v0.1.0  (proxy.golang.org indexes the tag)")
	fmt.Println("Consumers:  go get example.com/demo@v0.1.0")
	fmt.Println("Binaries:   tag + goreleaser (go install github.com/goreleaser/goreleaser@latest)")
	return nil
}

// Clean removes dist/ and clears the Go test cache (module cache kept).
func Clean() error {
	if err := os.RemoveAll("dist"); err != nil {
		return err
	}
	return run(goBin(), "clean", "-testcache")
}

// Shellrc prints a shell config snippet (append to ~/.zshrc).
func Shellrc() error {
	lines := []string{
		"# ===== Go dev setup =====",
		`export PATH="$(go env GOPATH)/bin:$PATH"`,
		`alias gt="go test ./..."`,
		`alias gm="mage"`,
		`alias gf="gofmt -w ."`,
	}
	fmt.Println(strings.Join(lines, "\n"))
	return nil
}
