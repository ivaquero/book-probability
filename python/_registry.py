"""Chart registry: maps a chart id to its ``make_*`` function.

Every chart module registers itself with :func:`chart` at import time, so
importing a module is the only side effect -- nothing plots, because each chart
is a function returning a ``Figure`` rather than top-level script code.
"""

from __future__ import annotations

from collections.abc import Callable

from ._io import image_path, split_chart_id

REGISTRY: dict[str, Callable] = {}


def reset_registry() -> None:
    """Clear all registrations. Intended for isolated tests only."""
    REGISTRY.clear()


def chart(chart_id: str):
    """Bind ``chart_id`` (``"<topic>/<name>"``) to a make-function.

    The id also fixes the output figure path via :func:`python._io.image_path`,
    so a chart's location in the book is decided by its registry key only.
    """
    split_chart_id(chart_id)  # fail fast on a malformed id

    def decorator(func: Callable) -> Callable:
        if chart_id in REGISTRY and REGISTRY[chart_id] is not func:
            msg = f"chart id {chart_id!r} registered twice"
            raise ValueError(msg)
        REGISTRY[chart_id] = func
        # setattr keeps the type checker happy: these attributes are added to
        # the function at runtime, not declared on Callable.
        setattr(func, "chart_id", chart_id)  # noqa: B010
        setattr(func, "image_path", image_path(chart_id))  # noqa: B010
        return func

    return decorator
