"""Smoke tests: every registered chart builds a figure with its shipped defaults.

Run from the repo root::

    uv run python -m unittest discover -s tests -v
"""

from __future__ import annotations

import tempfile
import unittest
from pathlib import Path

import matplotlib as mpl

mpl.use("Agg")  # headless CI: never open a window
import matplotlib.pyplot as plt

from python import _align, _io, _render, _static, cli
from python._registry import chart


class ChartSmokeTests(unittest.TestCase):
    def test_every_chart_returns_a_figure(self) -> None:
        registry = _render.load_all()
        self.assertGreater(len(registry), 0)
        for chart_id, func in sorted(registry.items()):
            with self.subTest(chart=chart_id):
                fig = func()
                self.assertIsNotNone(fig)
                self.assertTrue(hasattr(fig, "savefig"))
                plt.close(fig)

    def test_chart_id_and_path_agree(self) -> None:
        for chart_id, func in sorted(_render.load_all().items()):
            with self.subTest(chart=chart_id):
                self.assertEqual(func.chart_id, chart_id)
                self.assertEqual(func.image_path, _io.image_path(chart_id))

    def test_render_writes_to_temporary_root(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = _render.render("distrib/bern_pmf", root=tmp, dpi=50)
            self.assertTrue(path.is_file(), path)
            self.assertEqual(path.parent, Path(tmp) / "distrib")

    def test_render_rejects_unknown_parameter(self) -> None:
        with self.assertRaises(ValueError):
            _render.render("distrib/bern_pmf", overrides={"not_a_param": 1})

    def test_render_rejects_unknown_topic(self) -> None:
        with self.assertRaises(ValueError):
            _render.load_topic("unknown")


class ContractTests(unittest.TestCase):
    def test_split_chart_id_rejects_malformed(self) -> None:
        for bad in ("distrib", "a/b/c", "/name", "topic/"):
            with self.subTest(id=bad), self.assertRaises(ValueError):
                _io.split_chart_id(bad)

    def test_image_path_unknown_topic(self) -> None:
        with self.assertRaises(ValueError):
            _io.image_path("unknown/chart")

    def test_coerce(self) -> None:
        cases = {
            "true": True,
            "false": False,
            "3": 3,
            "0.5": 0.5,
            "1,2": [1, 2],
            "x": "x",
        }
        for raw, expected in cases.items():
            with self.subTest(raw=raw):
                self.assertEqual(cli.coerce(raw), expected)

    def test_parse_set(self) -> None:
        self.assertEqual(
            cli.parse_set(["ps=0.1,0.5", "title=hello"]),
            {"ps": [0.1, 0.5], "title": "hello"},
        )
        with self.assertRaises(ValueError):
            cli.parse_set(["missing_separator"])

    def test_registry_rejects_duplicate(self) -> None:
        with self.assertRaises(ValueError):

            @chart("distrib/bern_pmf")
            def duplicate() -> None:  # pragma: no cover - never called
                pass


class AuditTests(unittest.TestCase):
    def test_static_asset_is_cited_without_drift(self) -> None:
        static = min(_static.STATIC_ASSETS)
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            asset = base / static
            asset.parent.mkdir(parents=True)
            asset.write_bytes(b"png")
            (base / "ch.typ").write_text(f'#image("{static}")', encoding="utf-8")

            report = _align.audit(root=base)

            self.assertEqual(report["cited_unknown"], [])
            self.assertEqual(report["cited_missing"], [])
            self.assertEqual(report["orphan_pngs"], [])

    def test_missing_static_asset_is_reported(self) -> None:
        static = min(_static.STATIC_ASSETS)
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            (base / "ch.typ").write_text(f'#image("{static}")', encoding="utf-8")

            report = _align.audit(root=base)

            self.assertEqual(len(report["cited_missing"]), 1)
            self.assertIn(static, report["cited_missing"][0])
            self.assertIn("static asset", report["cited_missing"][0])


class RegressionTests(unittest.TestCase):
    def test_gaussian_repr_uses_variance_not_square(self) -> None:
        from python.trials import Gaussian

        self.assertEqual(repr(Gaussian(1.0, 4.0)), "N(μ=1.000, σ²=4.000)")


if __name__ == "__main__":
    unittest.main()
