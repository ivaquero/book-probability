"""Figures for 《极简概率导论》 -- one module per topic, one function per chart.

Charts are grouped by book topic, and the chart id drives everything::

    @chart("distrib/geom_pmf")      # python/distrib.py
    -> images/distrib/distrib-geom-pmf.png

Run the CLI from the repo root::

    uv run python -m python.cli list            # all charts
    uv run python -m python.cli check           # code / images / chapters agree?
    uv run python -m python.cli render distrib/geom_pmf --set ps=0.3
    uv run python -m python.cli gallery --topic distrib
"""

from __future__ import annotations

from ._io import IMAGES_ROOT, TOPICS, image_path
from ._registry import REGISTRY, chart
from ._render import gallery, load_all, params_of, render

__version__ = "0.2.0"

__all__ = [
    "IMAGES_ROOT",
    "REGISTRY",
    "TOPICS",
    "chart",
    "gallery",
    "image_path",
    "load_all",
    "params_of",
    "render",
]
