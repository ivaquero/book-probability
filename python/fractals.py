"""Fractal charts (Barnsley fern, Koch curve/flake, Sierpinski, multifractal dimensions)."""

from __future__ import annotations

import math

import matplotlib.pyplot as plt
import numpy as np
from matplotlib.patches import Polygon
from scipy.special import comb

from ._registry import chart
from ._style import set_style

# ---------------------------------------------------------------- helpers --


def koch_cmds(size, n):
    """Turtle command sequence for a Koch curve of order ``n``."""
    if n == 0:
        return [("move", size)]
    cmds = []
    for angle in (0, 60, -120, 60):
        cmds.append(("turn", angle))
        cmds.extend(koch_cmds(size / 3, n - 1))
    return cmds


def walk(cmds, start, heading=0.0):
    """Trace turtle ``cmds`` from ``start``, returning the visited ``(x, y)`` path."""
    x, y = start
    h = heading
    pts = [(x, y)]
    for kind, val in cmds:
        if kind == "turn":
            h = (h + val) % 360
        else:
            r = math.radians(h)
            x += val * math.cos(r)
            y += val * math.sin(r)
            pts.append((x, y))
    return pts


def snowflake_cmds(size, n):
    """Three Koch sides closing into the snowflake."""
    cmds = []
    for _ in range(3):
        cmds.extend(koch_cmds(size, n))
        cmds.append(("turn", -120))  # turtle.right(120)
    return cmds


def sierpinski_squares(x, y, length, level, acc):
    """Collect ``(lower-left x, y, side, level)`` squares of the fractal."""
    acc.append((x, y, length, level))
    if level == 0:
        return
    sierpinski_squares(x + length, y, length / 2, level - 1, acc)
    sierpinski_squares(x + length, y + length, length / 2, level - 1, acc)
    sierpinski_squares(x, y + length, length / 2, level - 1, acc)


def _mid(p, q):
    return ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)


def sierpinski_triangles(points, level, acc):
    """Collect ``(three vertices, level)`` triangles of the gasket."""
    acc.append((points, level))
    if level == 0:
        return
    m01 = _mid(points[0], points[1])
    m02 = _mid(points[0], points[2])
    m12 = _mid(points[1], points[2])
    sierpinski_triangles([points[0], m01, m02], level - 1, acc)
    sierpinski_triangles([points[1], m01, m12], level - 1, acc)
    sierpinski_triangles([points[2], m12, m02], level - 1, acc)


def _t1(p):
    x, y = p
    return 0.85 * x + 0.04 * y, -0.04 * x + 0.85 * y + 1.6


def _t2(p):
    x, y = p
    return 0.20 * x - 0.26 * y, 0.23 * x + 0.22 * y + 1.6


def _t3(p):
    x, y = p
    return -0.15 * x + 0.28 * y, 0.26 * x + 0.24 * y + 0.44


def _t4(p):
    _, y = p
    return 0.0, 0.16 * y


_TRANSFORMS = [_t1, _t2, _t3, _t4]
_PROBABILITIES = [0.85, 0.07, 0.07, 0.01]


def generate_fern(num_points, rng):
    points = [(0.0, 0.0)]
    current = np.array([0.0, 0.0])
    for _ in range(num_points):
        current = np.array(_TRANSFORMS[rng.choice(4, p=_PROBABILITIES)](current))
        points.append(tuple(current))
    return points


# ---------------------------------------------------------------- charts --


@chart("fractals/fern")
def make_fern(
    *, num_points=50000, seed=1, color="green", point_size=0.2, title="Barnsley Fern"
):
    """Barnsley-fern IFS: iterated affine maps chosen with fixed probabilities."""
    set_style()

    rng = np.random.default_rng(seed)
    pts = generate_fern(num_points, rng)
    xs, ys = zip(*pts, strict=True)

    fig = plt.figure(figsize=(6, 9))
    ax = fig.add_subplot()
    ax.scatter(xs, ys, s=point_size, c=color)
    ax.set(title=title)
    ax.axis("off")
    return fig


@chart("fractals/general_dim")
def make_general_dim(
    *,
    p1=1 / 9,
    p2=8 / 9,
    k=500,
    x_min=-20.0,
    x_max=20.0,
    tau_num=1000,
    dq_num=100,
    title="Generalized (Multifractal) Dimensions",
):
    """Two-bin multifractal: mass-exponent τ(q), generalized dimension D_q and
    the singularity spectrum f(α)."""
    set_style()

    log3 = np.log(3)
    log_inv3 = np.log(1 / 3)

    fig, axes = plt.subplots(3, 1, constrained_layout=True)

    # The tau curve
    xq = np.linspace(x_min, x_max, tau_num)
    tau = np.log(p1**xq + p2**xq) / log3
    axes[0].plot(xq, tau)
    axes[0].set(xlabel="$q$", ylabel=r"$τ(q)$")

    # The D_q curve
    x1 = np.linspace(x_min, 0.99, dq_num)
    x2 = np.linspace(0.99, x_max, dq_num)
    Dq1 = np.log(p1**x1 + p2**x1) / (log3 * (1 - x1))
    Dq2 = np.log(p2**x2 + p1**x2) / (log3 * (1 - x2))
    axes[1].plot(x1, Dq1, x2, Dq2)
    axes[1].set(xlabel="q", ylabel="$D_q$")

    # The f(alpha) curve
    s = np.arange(k)
    xa = (s * np.log(p1) + (k - s) * np.log(p2)) / (k * log_inv3)
    f = -(np.log(comb(k, s))) / (k * log_inv3)
    axes[2].plot(xa, f)
    axes[2].set(xlabel=r"$α$", ylabel=r"$f(α)$")

    fig.suptitle(title)
    return fig


@chart("fractals/koch_curve")
def make_koch_curve(
    *,
    size=600.0,
    n=3,
    start=(-300.0, -50.0),
    color="blue",
    linewidth=2.0,
    title="Koch Curve",
):
    """Order-``n`` Koch curve drawn from a start point heading east."""
    set_style()

    pts = walk(koch_cmds(size, n), start)
    xs, ys = zip(*pts, strict=True)

    fig, ax = plt.subplots(figsize=(8, 4))
    ax.plot(xs, ys, color=color, linewidth=linewidth)
    ax.set(xlabel="x", ylabel="y", title=title)
    ax.axis("equal")
    ax.axis("off")
    return fig


@chart("fractals/koch_flake")
def make_koch_flake(
    *,
    size=400.0,
    n=3,
    start=(-200.0, 100.0),
    color="blue",
    linewidth=2.0,
    title="Koch Snowflake",
):
    """Order-``n`` Koch snowflake: three Koch sides closing the flake."""
    set_style()

    pts = walk(snowflake_cmds(size, n), start)
    xs, ys = zip(*pts, strict=True)

    fig, ax = plt.subplots(figsize=(6, 6))
    ax.plot(xs, ys, color=color, linewidth=linewidth)
    ax.set(title=title)
    ax.axis("equal")
    ax.axis("off")
    return fig


@chart("fractals/sierpinski_square")
def make_sierpinski_square(
    *,
    start=(-100.0, -100.0),
    length=100.0,
    level=3,
    outer_color="blue",
    inner_color="lightgray",
    title="Sierpinski Squares",
):
    """Recursive quarter-squares: the base squares in blue, ancestors in gray."""
    set_style()

    acc = []
    sierpinski_squares(start[0], start[1], length, level, acc)

    fig, ax = plt.subplots(figsize=(6, 6))
    for x, y, side, lvl in acc:
        xs = [x, x + side, x + side, x, x]
        ys = [y, y, y + side, y + side, y]
        ax.plot(xs, ys, color=outer_color if lvl == 0 else inner_color)

    ax.set(title=title)
    ax.axis("equal")
    ax.axis("off")
    return fig


@chart("fractals/sierpinski_triangle")
def make_sierpinski_triangle(
    *,
    points=((-100, -50), (0, 100), (100, -50)),
    level=3,
    colormap=("blue", "red", "green", "white", "yellow", "violet", "orange"),
    edgecolor="black",
    title="Sierpinski Triangles",
):
    """Recursive filled triangles, one colour per recursion depth."""
    set_style()

    acc = []
    sierpinski_triangles([list(p) for p in points], level, acc)

    fig, ax = plt.subplots(figsize=(6, 6))
    for tri, lvl in acc:
        ax.add_patch(
            Polygon(
                tri,
                closed=True,
                facecolor=colormap[lvl],
                edgecolor=edgecolor,
                linewidth=0.3,
            )
        )

    ax.autoscale()
    ax.set(title=title)
    ax.axis("equal")
    ax.axis("off")
    return fig
