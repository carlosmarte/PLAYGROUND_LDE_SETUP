import pytest

import demo_setuptools
from demo_setuptools import greet


def test_greet_default():
    assert greet() == "Hello, world!"


def test_greet_named():
    assert greet("setuptools") == "Hello, setuptools!"


def test_c_extension_agrees_with_pure_python():
    if not demo_setuptools.HAS_C_EXTENSION:
        pytest.skip("C extension not built (rebuild with DEMO_BUILD_EXT=1)")
    assert demo_setuptools._greet_c("setuptools") == "Hello, setuptools!"
