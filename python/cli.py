"""``imgsci`` command line interface (run as ``python -m python.cli``).

Sub-commands
------------
list [topic]       List registered charts and the PNG each one writes.
path <id>          Print the canonical figure path for a chart id.
params <id>        Show the parameter defaults a chart ships with.
render <id>        Render one chart, optionally overriding parameters.
gallery [topic]    Re-render charts into ``images/``.
check              Verify chapters / images/ / registry agree.
"""

from __future__ import annotations

import argparse
import pathlib
import sys

from . import _align, _io, _render


def coerce(value: str):
    """Best-effort typing for a CLI ``--set key=value`` scalar.

    Supports ``int``, ``float``, ``bool``, comma-separated lists, else ``str``.
    """
    text = value.strip()
    lowered = text.lower()
    if lowered in {"true", "false"}:
        return lowered == "true"
    if "," in text:
        return [coerce(part) for part in text.split(",")]
    try:
        return int(text)
    except ValueError:
        pass
    try:
        return float(text)
    except ValueError:
        return text


def parse_set(items) -> dict:
    """Parse ``["k=v", "ps=0.1,0.5"]`` into a typed dict of chart overrides."""
    overrides: dict = {}
    for item in items or []:
        key, sep, raw = item.partition("=")
        if not sep:
            msg = f"--set expects key=value, got {item!r}"
            raise ValueError(msg)
        overrides[key.strip()] = coerce(raw)
    return overrides


def _shown(path: pathlib.Path) -> str:
    repo = _io.IMAGES_ROOT.parent
    try:
        return path.relative_to(repo).as_posix()
    except ValueError:
        return path.as_posix()


def _cmd_list(args: argparse.Namespace) -> int:
    charts = sorted(_render.load_all())
    ids = [c for c in charts if args.topic is None or c.startswith(f"{args.topic}/")]
    if not ids:
        print(f"no charts registered under topic {args.topic!r}")
        return 1
    for chart_id in ids:
        title = _render.params_of(chart_id).get("title", "")
        print(f"{chart_id:<26} {_shown(_io.image_path(chart_id)):<40} {title}")
    print(f"\n{len(ids)} chart(s); topics: {', '.join(_io.TOPICS)}")
    return 0


def _cmd_path(args: argparse.Namespace) -> int:
    print(_shown(_io.image_path(args.chart_id, root=args.root)))
    return 0


def _cmd_render(args: argparse.Namespace) -> int:
    path = _render.render(
        args.chart_id,
        overrides=parse_set(args.set),
        out=args.out,
        root=args.root,
        dpi=args.dpi,
    )
    print(f"wrote {_shown(path)}")
    return 0


def _cmd_gallery(args: argparse.Namespace) -> int:
    paths = _render.gallery(
        topic=args.topic, root=args.root, only_missing=args.missing, dpi=args.dpi
    )
    for path in paths:
        print(f"wrote {_shown(path)}")
    print(f"rendered {len(paths)} chart(s)")
    return 0


def _cmd_params(args: argparse.Namespace) -> int:
    """Print the keyword defaults, i.e. the parameters the shipped figure uses."""
    for key, value in _render.params_of(args.chart_id).items():
        print(f"{key} = {value!r}")
    return 0


def _cmd_check(_: argparse.Namespace) -> int:
    report = _align.audit()
    problems = 0
    for key in ("cited_unknown", "cited_missing", "orphan_pngs"):
        items = report[key]
        problems += len(items)
        label = {
            "cited_unknown": "章节引用了代码不会生成的图片",
            "cited_missing": "章节引用的图片尚未渲染",
            "orphan_pngs": "images/ 里存在代码不生成的图片",
        }[key]
        print(f"[{'FAIL' if items else 'ok'}] {label}: {len(items)}")
        for item in items:
            print(f"        - {item}")
    uncited = report["uncited_charts"]
    print(f"[info] 已可生成但章节未引用的图: {len(uncited)}")
    if problems:
        print(f"\n{problems} 处不一致，见上。")
        return 1
    print("\n代码 / images/ / 章节三方一致。")
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="python -m python.cli", description="Figures for book-probability"
    )
    sub = parser.add_subparsers(dest="command", required=True)

    p_list = sub.add_parser("list", help="list all charts and their output paths")
    p_list.add_argument("topic", nargs="?", help="restrict to one topic")
    p_list.set_defaults(func=_cmd_list)

    p_path = sub.add_parser("path", help="print the canonical PNG path for a chart id")
    p_path.add_argument("chart_id", help="e.g. distrib/geom_pmf")
    p_path.add_argument("--root", help="treat this directory as the repo root")
    p_path.set_defaults(func=_cmd_path)

    p_render = sub.add_parser("render", help="render one chart by id")
    p_render.add_argument("chart_id", help="e.g. distrib/geom_pmf")
    p_render.add_argument(
        "--set",
        action="append",
        metavar="KEY=VALUE",
        help="override a parameter (repeatable); lists use commas, e.g. --set ps=0.1,0.5",
    )
    p_render.add_argument("--out", help="explicit output PNG path")
    p_render.add_argument("--root", help="render into another asset root")
    p_render.add_argument(
        "--dpi",
        type=int,
        help=f"save resolution (default {_io.DEFAULT_DPI}; 100 = legacy assets)",
    )
    p_render.set_defaults(func=_cmd_render)

    p_gallery = sub.add_parser("gallery", help="re-render charts into images/")
    p_gallery.add_argument("--topic", help="restrict to one topic, e.g. distrib")
    p_gallery.add_argument("--root", help="render into another asset root (dry run)")
    p_gallery.add_argument(
        "--missing",
        action="store_true",
        help="skip charts whose canonical PNG already exists",
    )
    p_gallery.add_argument(
        "--dpi",
        type=int,
        help=f"save resolution (default {_io.DEFAULT_DPI}; 100 = legacy assets)",
    )
    p_gallery.set_defaults(func=_cmd_gallery)

    p_params = sub.add_parser("params", help="show a chart's parameter defaults")
    p_params.add_argument("chart_id", help="e.g. distrib/bin_pmf")
    p_params.set_defaults(func=_cmd_params)

    p_check = sub.add_parser("check", help="chapters / images/ / registry agree?")
    p_check.set_defaults(func=_cmd_check)

    return parser


def main(argv=None) -> int:
    args = build_parser().parse_args(argv)
    try:
        return args.func(args)
    except (ValueError, KeyError) as exc:
        # Invalid ids / overrides are user errors: print the message, not a traceback.
        print(f"error: {exc.args[0] if exc.args else exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
