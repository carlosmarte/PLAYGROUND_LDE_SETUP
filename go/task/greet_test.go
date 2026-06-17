package demo

import "testing"

func TestGreetDefault(t *testing.T) {
	if got := Greet(""); got != "Hello, world!" {
		t.Fatalf("Greet(%q) = %q, want %q", "", got, "Hello, world!")
	}
}

func TestGreetNamed(t *testing.T) {
	if got := Greet("Go"); got != "Hello, Go!" {
		t.Fatalf("Greet(%q) = %q, want %q", "Go", got, "Hello, Go!")
	}
}
