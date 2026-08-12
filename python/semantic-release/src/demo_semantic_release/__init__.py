"""Tiny example package for the python-semantic-release setup."""

# Rewritten by `semantic-release version` (see version_variables in pyproject.toml).
__version__ = "0.1.0"


def greet(name: str = "world") -> str:
    """Return a friendly greeting."""
    return f"Hello, {name}!"
