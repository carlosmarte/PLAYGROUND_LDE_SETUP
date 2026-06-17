// Package demo is a tiny example library wired for the Go local-dev + CI setup.
package demo

// Greet returns a friendly greeting. An empty name defaults to "world".
func Greet(name string) string {
	if name == "" {
		name = "world"
	}
	return "Hello, " + name + "!"
}
