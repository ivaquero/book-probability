"""Where figures live: one rule, one place.

Canonical layout (mirrors the module layout, so a chart id tells you both its
source module and its output file)::

    python/<topic>.py  ::  @chart("<topic>/<name>")  ->  images/<topic>/<topic>-<name>.png

    Underscores inside ``<name>`` become hyphens. A stem has at most two ``-``
    and no dots; extra segments are concatenated directly.

``images/`` is the asset folder the Typst chapters cite, so renaming a chart id
renames the figure. Keep them in sync with ``uv run python -m python.cli check``,
which fails when a chapter cites an unknown or missing figure, or when an
unregistered PNG appears. Imported (non-generated) figures are declared in
:mod:`._static`.
"""

from __future__ import annotations

import pathlib

# <repo>/python/_io.py -> parent.parent == <repo>
IMAGES_ROOT = pathlib.Path(__file__).resolve().parent.parent / "images"

DEFAULT_DPI = 150


def _discover_topics() -> tuple[str, ...]:
    """Topic names = public ``python/<topic>.py`` modules, sorted.

    A module counts as a topic when it exports at least one ``@chart``; discovery
    here stays name-based (no import) to avoid a cycle with ``_render``.
    """
    here = pathlib.Path(__file__).resolve().parent
    names = (
        p.stem
        for p in here.glob("*.py")
        if not p.name.startswith("_") and p.name != "cli.py"
    )
    return tuple(sorted(names))


TOPICS = _discover_topics()


def split_chart_id(chart_id: str) -> tuple[str, str]:
    """``"distrib/geom_pmf"`` -> ``("distrib", "geom_pmf")``."""
    topic, _, name = chart_id.partition("/")
    if not topic or not name or "/" in name:
        msg = f"chart id must look like '<topic>/<name>', got {chart_id!r}"
        raise ValueError(msg)
    return topic, name


def _image_stem(topic: str, name: str) -> str:
    """Filename stem with no underscores, at most two hyphens and no dots."""
    parts = f"{topic}-{name.replace('_', '-')}".split("-")
    if len(parts) <= 3:
        return "-".join(parts)
    return "-".join(parts[:3]) + "".join(parts[3:])


def image_path(chart_id: str, root: str | pathlib.Path | None = None) -> pathlib.Path:
    """Return the canonical ``<IMAGES_ROOT>/<topic>/...png`` path, without disk IO."""
    topic, name = split_chart_id(chart_id)
    if topic not in TOPICS:
        msg = f"unknown topic {topic!r} in chart id {chart_id!r}; expected one of {TOPICS}"
        raise ValueError(msg)
    base = pathlib.Path(root) if root is not None else IMAGES_ROOT
    return base / topic / (_image_stem(topic, name) + ".png")


def save(fig, path: str | pathlib.Path, dpi: int = DEFAULT_DPI) -> pathlib.Path:
    """Persist a matplotlib ``Figure`` to *path*, creating parent dirs."""
    target = pathlib.Path(path)
    target.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(target, dpi=dpi)
    return target
