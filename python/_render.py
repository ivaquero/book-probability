"""Render pipeline: chart id -> topic module -> make-function -> Figure -> PNG.

There is no separate parameter file: the keyword defaults in each ``make_*``
signature are the single source of truth for the figure the book ships, and
``--set`` overrides them for one-off variants.
"""

from __future__ import annotations

import importlib
import inspect
import pathlib
from collections.abc import Callable

from . import _io
from ._io import TOPICS, image_path, save
from ._registry import REGISTRY

_LOADED: set[str] = set()


def reset_loaded() -> None:
    """Forget which topic modules were imported. Intended for isolated tests only."""
    _LOADED.clear()


def load_topic(topic: str) -> None:
    """Import ``python/<topic>.py`` so its ``@chart`` decorators register."""
    if topic in _LOADED:
        return
    if topic not in TOPICS:
        msg = f"unknown topic {topic!r}; expected one of {TOPICS}"
        raise ValueError(msg)
    importlib.import_module(f".{topic}", __package__)
    _LOADED.add(topic)


def load_all() -> dict[str, Callable]:
    """Import every topic module and return the populated registry."""
    for topic in TOPICS:
        load_topic(topic)
    return REGISTRY


def topics_of(chart_id: str) -> str:
    topic, _ = _io.split_chart_id(chart_id)
    return topic


def params_of(chart_id: str) -> dict[str, object]:
    """Keyword defaults of a chart, i.e. the parameters the shipped figure uses."""
    topic, _ = _io.split_chart_id(chart_id)
    load_topic(topic)
    func = REGISTRY[chart_id]
    return {
        p.name: p.default
        for p in inspect.signature(func).parameters.values()
        if p.default is not inspect.Parameter.empty
    }


def _close(fig) -> None:
    """Release a matplotlib Figure so ``gallery`` does not leak every image."""
    try:
        import matplotlib.pyplot as plt
    except ModuleNotFoundError:  # plotting lib absent -- nothing to release
        return
    plt.close(fig)


def render(
    chart_id: str,
    *,
    overrides: dict | None = None,
    out: str | pathlib.Path | None = None,
    root: str | pathlib.Path | None = None,
    dpi: int | None = None,
) -> pathlib.Path:
    """Render one chart by id; ``out``/``root`` redirect the PNG off the book tree."""
    load_topic(topics_of(chart_id))
    if chart_id not in REGISTRY:
        msg = f"no chart registered as {chart_id!r}"
        raise ValueError(msg)
    func = REGISTRY[chart_id]

    allowed = params_of(chart_id)
    for key in overrides or {}:
        if key not in allowed:
            msg = f"{chart_id} has no parameter {key!r}; available: {', '.join(sorted(allowed))}"
            raise ValueError(msg)

    fig = func(**(overrides or {}))
    target = pathlib.Path(out) if out else image_path(chart_id, root=root)
    saved = save(fig, target, dpi=_io.DEFAULT_DPI if dpi is None else dpi)
    _close(fig)
    return saved


def gallery(
    topic: str | None = None,
    *,
    root: str | pathlib.Path | None = None,
    only_missing: bool = False,
    dpi: int | None = None,
) -> list[pathlib.Path]:
    """Render every registered chart (optionally one topic, or only absent PNGs)."""
    if topic is not None:
        load_topic(topic)
        ids = sorted(i for i in REGISTRY if topics_of(i) == topic)
    else:
        ids = sorted(load_all())
    written: list[pathlib.Path] = []
    for chart_id in ids:
        target = image_path(chart_id, root=root)
        if only_missing and target.exists():
            continue
        written.append(render(chart_id, root=root, dpi=dpi))
    return written
