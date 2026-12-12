"""Alignment check between the three things that must agree.

1. the registry   -- every ``@chart("<topic>/<name>")`` in ``python/``
2. the asset tree -- ``images/<topic>/<topic>_<name>.png`` (rule in :mod:`._io`)
3. the chapters   -- ``image("images/...")`` calls in the ``*.typ`` files

``audit()`` returns the drift, so renaming a chart, forgetting to render a figure
or citing a typo in a chapter is caught here instead of by ``typst compile``
printing a blank box. The expected path always comes from
:func:`python._io.image_path`, the single source of truth for the naming rule.
"""

from __future__ import annotations

import difflib
import pathlib
import re

from . import _io
from ._render import load_all

_IMAGE_RE = re.compile(r'image\("(?P<path>images/[^"]+\.png)"')


def chapter_references(root: str | pathlib.Path | None = None) -> dict[str, list[str]]:
    """Map ``"images/distrib/distrib_bin_pmf.png"`` -> the chapters that cite it."""
    base = pathlib.Path(root) if root is not None else _io.IMAGES_ROOT.parent
    found: dict[str, list[str]] = {}
    for typ in sorted(base.glob("*.typ")):
        for match in _IMAGE_RE.finditer(typ.read_text(encoding="utf-8")):
            found.setdefault(match.group("path"), []).append(typ.name)
    return found


def chart_paths() -> dict[str, str]:
    """``{chart_id: "images/<topic>/<topic>_<name>.png"}`` relative to the repo."""
    base = _io.IMAGES_ROOT.parent
    return {
        chart_id: _io.image_path(chart_id).relative_to(base).as_posix()
        for chart_id in sorted(load_all())
    }


def _suggest(path: str, charts: dict[str, str]) -> str:
    """Nearest chart id for a stale chapter reference (typo or old naming)."""
    stem = pathlib.PurePosixPath(path).stem
    topic = pathlib.PurePosixPath(path).parent.name
    same_topic = {
        cid.rsplit("/", 1)[-1]: cid for cid in charts if cid.startswith(f"{topic}/")
    }
    all_names = {cid.rsplit("/", 1)[-1]: cid for cid in charts}
    guess = difflib.get_close_matches(stem, list(same_topic), n=1, cutoff=0.5)
    if not guess:
        guess = difflib.get_close_matches(stem, list(all_names), n=1, cutoff=0.7)
    if not guess:
        return ""
    cid = same_topic.get(guess[0]) or all_names[guess[0]]
    return f"closest chart {cid} -> {charts[cid]}"


def audit(root: str | pathlib.Path | None = None) -> dict[str, list[str]]:
    """Report drift between chapters, ``images/`` and the registry.

    Empty lists in the first three keys mean everything agrees; ``uncited_charts``
    is informational (figures the toolkit can draw but no chapter asks for yet).
    """
    base = pathlib.Path(root) if root is not None else _io.IMAGES_ROOT.parent
    refs = chapter_references(base)
    charts = chart_paths()
    by_path: dict[str, str] = {v: k for k, v in charts.items()}

    on_disk = {
        p.relative_to(base).as_posix()
        for p in _io.IMAGES_ROOT.rglob("*.png")
        if p.is_file()
    }

    return {
        # a chapter cites a figure no chart writes -> broken include or stale name
        "cited_unknown": [
            f"{p} (cited in {', '.join(refs[p])}; {hint or 'no matching chart'})"
            for p, hint in (
                (p, _suggest(p, charts)) for p in sorted(refs) if p not in by_path
            )
        ],
        # canonical chart path is cited but the PNG is not on disk -> render it
        "cited_missing": [
            f"{p} (chart {by_path[p]}, cited in {', '.join(refs[p])})"
            for p in sorted(refs)
            if p in by_path and not (base / p).exists()
        ],
        # PNG on disk that no chart produces -> stale asset, rename or delete
        "orphan_pngs": sorted(on_disk - set(by_path)),
        # charts available but not cited by any chapter (informational)
        "uncited_charts": sorted(p for p in charts.values() if p not in refs),
    }
