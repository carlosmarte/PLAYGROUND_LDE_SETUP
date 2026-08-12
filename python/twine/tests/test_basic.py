from demo_twine import greet


def test_greet_default():
    assert greet() == "Hello, world!"


def test_greet_named():
    assert greet("twine") == "Hello, twine!"
