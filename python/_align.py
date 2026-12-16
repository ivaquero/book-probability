"""Alignment check between the three things that must agree.

1. the registry   -- every ``@chart("<topic>/<name>")`` in ``python/``
2. the asset tree -- ``images/<topic>/<topic>-<name>.png`` (rule in :mod:`._io`)
3. the chapters   -- ``image("images/...")`` calls in the ``*.typ`` files

Figures listed in :mod:`._static` are imported diagrams: they are known assets
too, even though no chart writes them.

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
from ._static import STATIC_ASSETS

_IMAGE_RE = re.compile(r'#?image\(\s*["\'](?P<path>images/[^"\']+\.png)["\']')


def chapter_references(root: str | pathlib.Path | None = None) -> dict[str, list[str]]:
    """Map ``"images/distrib/distrib-bin-pmf.png"`` -> the chapters that cite it."""
    base = pathlib.Path(root) if root is not None else _io.IMAGES_ROOT.parent
    found: dict[str, list[str]] = {}
    for typ in sorted(base.glob("*.typ")):
        for match in _IMAGE_RE.finditer(typ.read_text(encoding="utf-8")):
            found.setdefault(match.group("path"), []).append(typ.name)
    return found


def chart_paths(root: str | pathlib.Path | None = None) -> dict[str, str]:
    """``{chart_id: "images/<topic>/<topic>-<name>.png"}`` relative to the repo root."""
    base = pathlib.Path(root) if root is not None else _io.IMAGES_ROOT.parent
    images = base / "images"
    return {
        chart_id: _io.image_path(chart_id, root=images).relative_to(base).as_posix()
        for chart_id in sorted(load_all())
    }


def _leading(key: str, name: str) -> int:
    """Shared prefix length -- breaks difflib ties toward the real chart name."""
    i = 0
    while i < min(len(key), len(name)) and key[i] == name[i]:
        i += 1
    return i


def _suggest(path: str, charts: dict[str, str]) -> str:
    """Nearest chart id for a stale chapter reference (typo, hyphens, old folder).

    Candidate keys go from the raw stem down to the bare chart name, because
    ``images/distrib/distrib_caushy_pdf.png`` should match ``distrib/cauchy_pdf``
    and ``images/trials/metric-sem.png`` should match ``metric/sem``.
    """
    stem = pathlib.PurePosixPath(path).stem
    by_name = {cid.rsplit("/", 1)[-1]: cid for cid in charts}

    variants = {stem, stem.replace("-", "_")}
    variants.update(v.replace(".", "-") for v in tuple(variants))
    variants.update(v.replace(".", "_") for v in tuple(variants))
    keys = []
    for variant in variants:
        keys.append(variant)
        keys.extend(
            variant[len(topic) + 1 :]
            for topic in _io.TOPICS
            if variant.startswith((f"{topic}_", f"{topic}-"))
        )
    specific_first = list(reversed(keys))

    for key in specific_first:
        if key in by_name:
            return _hint(by_name[key], charts)
    for key in specific_first:
        cands = difflib.get_close_matches(key, list(by_name), n=5, cutoff=0.6)
        if cands:
            best = max(
                cands,
                key=lambda nm: (
                    _leading(key, nm),
                    difflib.SequenceMatcher(None, key, nm).ratio(),
                ),
            )
            return _hint(by_name[best], charts)
    for key in specific_first:  # last resort, and never for 1-3 char fragments
        if len(key) < 4:
            continue
        for name, cid in by_name.items():
            if name in key or key in name:
                return _hint(cid, charts)
    return ""


def _hint(chart_id: str, charts: dict[str, str]) -> str:
    return f"closest chart {chart_id} -> {charts[chart_id]}"


def audit(root: str | pathlib.Path | None = None) -> dict[str, list[str]]:
    """Report drift between chapters, ``images/`` and the registry.

    Empty lists in the first three keys mean everything agrees; ``uncited_charts``
    is informational (figures the toolkit can draw but no chapter asks for yet).
    """
    base = pathlib.Path(root) if root is not None else _io.IMAGES_ROOT.parent
    refs = chapter_references(base)
    charts = chart_paths(base)
    by_path: dict[str, str] = {v: k for k, v in charts.items()}
    known = set(by_path) | STATIC_ASSETS

    on_disk = {
        p.relative_to(base).as_posix()
        for p in (base / "images").rglob("*.png")
        if p.is_file()
    }

    cited_missing = [
        f"{p} (chart {by_path[p]}, cited in {', '.join(refs[p])})"
        for p in sorted(refs.keys() & by_path.keys())
        if not (base / p).exists()
    ]
    cited_missing += [
        f"{p} (static asset, cited in {', '.join(refs[p])})"
        for p in sorted(refs.keys() & STATIC_ASSETS)
        if not (base / p).exists()
    ]
    cited_missing.sort()

    return {
        # cited figure neither generated nor declared as an imported asset
        "cited_unknown": [
            f"{p} (cited in {', '.join(refs[p])}; {hint or 'no matching chart'})"
            for p, hint in (
                (p, _suggest(p, charts)) for p in sorted(refs) if p not in known
            )
        ],
        # cited path is known but the PNG is not on disk -> render or restore it
        "cited_missing": cited_missing,
        # PNG on disk that neither a chart nor the static list accounts for
        "orphan_pngs": sorted(on_disk - known),
        # charts available but not cited by any chapter (informational)
        "uncited_charts": sorted(p for p in charts.values() if p not in refs),
    }
