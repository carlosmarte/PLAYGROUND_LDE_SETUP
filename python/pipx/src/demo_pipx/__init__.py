"""Tiny example package for the pipx setup."""

__version__ = "0.1.0"


def greet(name: str = "world") -> str:
    """Return a friendly greeting."""
    return f"Hello, {name}!"


def main() -> None:
    """Console entry point (so the project is pipx-installable as an app)."""
    print(greet())
