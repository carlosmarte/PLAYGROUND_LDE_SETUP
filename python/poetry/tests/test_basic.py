from demo_poetry import greet


def test_greet_default():
    assert greet() == "Hello, world!"


def test_greet_named():
    assert greet("poetry") == "Hello, poetry!"
