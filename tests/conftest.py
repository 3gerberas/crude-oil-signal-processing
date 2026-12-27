"""Applied to every test in the tree."""

from __future__ import annotations

import sys

import pytest


@pytest.fixture(autouse=True)
def close_figures():
    """No figure outlives its test, also when an assertion fails before the test closes it.

    `test_write_figure_writes_an_svg_and_closes_it` counts the open figures, so a figure left
    open by a test in another file made it fail, though only when that file ran first. A
    figure that a module fixture shares stays usable: closing it only removes it from pyplot.
    """
    yield
    pyplot = sys.modules.get("matplotlib.pyplot")
    if pyplot is not None:
        pyplot.close("all")
