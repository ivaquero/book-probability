"""Statistical trial demonstrations (CLT, LLN, 3-sigma, convolution, Gaussian product)."""

from __future__ import annotations

from typing import NamedTuple

import matplotlib.pyplot as plt
import numpy as np
from matplotlib.figure import Figure
from scipy import stats

from ._registry import chart
from ._style import set_style

# ---------------------------------------------------------------- helpers --


class Gaussian(NamedTuple):
    mean: float
    var: float

    def __repr__(self):
        return f"N(μ={self.mean:.3f}, σ²={self.var:.3f})"


def gaussian_product(g1: Gaussian, g2: Gaussian) -> Gaussian:
    mean = (g1.var * g2.mean + g2.var * g1.mean) / (g1.var + g2.var)
    variance = (g1.var * g2.var) / (g1.var + g2.var)
    return Gaussian(mean, variance)


def plot_gaussian_product(ax, xs, g1: Gaussian, g2: Gaussian):
    g_product = gaussian_product(g1, g2)

    for g, ls in zip([g1, g2, g_product], ["-", "-", "--"], strict=True):
        ys = [stats.norm(g.mean, g.var**0.5).pdf(x) for x in xs]
        ax.plot(xs, ys, linestyle=ls, label=f"$N({g.mean:.2f}, {g.var:.2f})$")

    ax.grid(True)
    ax.legend()


# ---------------------------------------------------------------- charts --


@chart("trials/clt")
def make_clt(
    *,
    n_sim=10000,
    ns=(12, 32, 256),
    bins=20,
    colors=("blue", "green", "orange"),
    alphas=(0.4, 0.4, 0.6),
    loc=1,
    seed=42,
    title="Central Limit Theorem",
) -> Figure:
    """Sampling distribution of the mean of ``n`` exponentials, for growing ``n``."""
    set_style()

    rng = np.random.default_rng(seed)

    fig, axes = plt.subplots(
        1, len(ns), figsize=(4 * len(ns), 4), constrained_layout=True, sharey=True
    )

    for ax, n, color, alpha in zip(axes, ns, colors, alphas, strict=True):
        x = stats.expon.rvs(loc=loc, size=n_sim * n, random_state=rng).reshape(
            (n_sim, n)
        )
        x_bar = x.mean(axis=1)

        ax.hist(x_bar, bins=bins, color=color, alpha=alpha)
        ax.set(
            xlim=[1.25, 3.25], title=f"{n} draws from Expo({loc})", xlabel=r"$\bar{X}$"
        )

    axes[0].set(ylabel="Frequency")
    return fig


@chart("trials/conv_unif")
def make_conv_unif(
    *, n_trials=100000, bins=20, seed=42, color="blue", title="Histogram of $T = X + Y$"
) -> Figure:
    """Histogram of ``T = X + Y`` for two i.i.d. uniforms (triangular law)."""
    set_style()

    rng = np.random.default_rng(seed)
    x = stats.uniform.rvs(size=n_trials, random_state=rng)
    y = stats.uniform.rvs(size=n_trials, random_state=rng)
    t = x + y

    fig, ax = plt.subplots()
    ax.hist(t, bins=bins, color=color)
    ax.set(xlabel="$x + y$", ylabel="Frequency", title=title)
    return fig


@chart("trials/lln")
def make_lln(
    *,
    n_sim=1000,
    p=0.5,
    seed=42,
    yticks=(0.0, 0.5, 1.0),
    title="Visualizing the Law of Large Numbers",
) -> Figure:
    """Running mean of Bernoulli(p) trials converging to ``p``."""
    set_style()

    rng = np.random.default_rng(seed)
    x = stats.binom.rvs(1, p, size=n_sim, random_state=rng)
    x_bar = np.cumsum(x) / np.arange(1, n_sim + 1)

    x = np.arange(1, n_sim + 1)
    y = x_bar

    fig, ax = plt.subplots(figsize=(10, 5))

    ax.plot(x, y, label=r"$\bar{X}$")
    ax.hlines(p, 0, n_sim, linestyle="dotted", alpha=0.5, label=f"$p={p}$")

    ax.set(
        xlim=[0, n_sim],
        xlabel="$n$: number of trials",
        yticks=yticks,
        ylabel=r"$\bar{X}_n$",
        title=title,
    )
    ax.legend()
    return fig


@chart("trials/norm_3sigma")
def make_norm_3sigma(
    *,
    loc=0.0,
    scale=1.0,
    n_sigma=3,
    colors=("red", "orange", "yellow"),
    alphas=(0.2, 0.2, 0.1),
    x_min=-3.0,
    x_max=3.0,
    x_num=100,
    y_min=0.0,
    y_max=0.45,
    title="Percentage of X falling between $i$ σ",
) -> Figure:
    """Normal PDF with the ``1σ/2σ/3σ`` bands shaded and their coverage labelled."""
    set_style()

    fig, ax = plt.subplots(figsize=(6, 4))

    func = stats.norm(loc, scale)
    X = np.linspace(x_min, x_max, x_num)
    y = func.pdf(X)

    ax.plot(X, y, color="r", alpha=alphas[-1])

    for i in range(n_sigma):
        start = loc - scale * (i + 1)
        end = loc + scale * (i + 1)
        y_fall = func.cdf(end) - func.cdf(start)

        X_dist = X[end >= X][X[end >= X] >= start]
        y_dist = func.pdf(X_dist)
        ax.fill_between(
            X_dist,
            y_dist,
            color=colors[i],
            alpha=alphas[i],
            label=f"i = {i + 1}, % = {round(y_fall, 3)}",
        )

    ax.set(xlim=(x_min, x_max), ylim=(y_min, y_max), title=title)
    ax.legend()
    return fig


@chart("trials/norm-pdf-cdf")
def make_norm_pdf_cdf(
    *, loc=0.0, scale=1.0, x_min=-4.0, x_max=4.0, x_num=201, title="Normal PDF and CDF"
) -> Figure:
    """Left: normal PDF with the ``[x_min, loc]`` area shaded; right: the CDF."""
    set_style()

    fig, axes = plt.subplots(1, 2, figsize=(8, 4))

    func = stats.norm(loc, scale)

    x = np.linspace(x_min, x_max, x_num)
    y = func.pdf(x)

    ix = np.linspace(x_min, loc)
    iy = func.pdf(ix)

    shade = [(x_min, 0), *zip(ix, iy, strict=True), (loc, 0)]
    polygon = plt.Polygon(shade, facecolor="0.9", edgecolor="0.5")
    axes[0].plot(x, y)
    axes[0].add_patch(polygon)

    axes[0].text(
        0.2 * (x_min + loc),
        0.25 * func.pdf(loc),
        "CDF(x)",
        horizontalalignment="center",
        fontsize="small",
    )
    axes[0].set(xlabel="x", ylabel="PDF(x)")

    y_ = func.cdf(x)
    axes[1].plot(x, y_)
    axes[1].plot(loc, func.cdf(loc), marker="o", color="b")

    axes[1].axvline(x=loc, ymin=0.05, ymax=1, ls="--")
    axes[1].set(xlabel="x", ylabel="CDF(x)")

    fig.suptitle(title)
    return fig


@chart("trials/prod_gaussian")
def make_prod_gaussian(
    *,
    mean_1=1.0,
    var_1=10.0,
    mean_2=5.0,
    var_2=5.0,
    x_min=-15.0,
    x_max=15.0,
    x_num=100,
    title="Product of Two Gaussians",
) -> Figure:
    """Two Gaussians and (up to a constant) their product ``N(m1,v1)·N(m2,v2)``."""
    set_style()

    fig, ax = plt.subplots()
    xs = np.linspace(x_min, x_max, x_num)
    plot_gaussian_product(ax, xs, Gaussian(mean_1, var_1), Gaussian(mean_2, var_2))
    ax.set(title=title)
    return fig
