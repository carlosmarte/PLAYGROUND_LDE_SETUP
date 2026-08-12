from demo_semantic_release import greet


def test_greet_default():
    assert greet() == "Hello, world!"


def test_greet_named():
    assert greet("semantic-release") == "Hello, semantic-release!"
