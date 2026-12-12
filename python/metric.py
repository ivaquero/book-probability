"""Statistic / information metric charts (entropy, SEM, covariance ellipse and 3D covariance)."""

from __future__ import annotations

import math

import matplotlib.pyplot as plt
import numpy as np
from matplotlib import cm, patches
from scipy import stats

from ._registry import chart
from ._style import set_style

# ---------------------------------------------------------------- helpers --


def sort_eigval(cov, asc=True):
    eigval, eigvec = np.linalg.eigh(cov)
    order = eigval.argsort()

    return eigval[order], eigvec[:, order]


def plot_3d_covariance(ax, mean, cov, std=1.0, color=None, alpha=1.0, N=60, **kwargs):
    mean = np.atleast_2d(mean)
    if mean.shape != (1, 3):
        raise ValueError("mean must be convertible to a 1x3 row vector")
    if cov.shape != (3, 3):
        raise ValueError("covariance matrix must be 3x3")

    mean = mean[0]
    cov = np.asarray(cov)
    eigval, eigvec = sort_eigval(cov)
    if eigval[0] < 0:
        raise ValueError("covariance matrix must be positive definite")
    radii = std * np.sqrt(np.real(eigval))

    # calculate cartesian coordinates for the ellipsoid surface
    # (``math.cos`` cannot take the arrays below, hence the numpy versions)
    u = np.linspace(0.0, 2.0 * math.pi, N)
    v = np.linspace(0.0, math.pi, N)
    x = np.outer(np.cos(u), np.sin(v)) * radii[0]
    y = np.outer(np.sin(u), np.sin(v)) * radii[1]
    z = np.outer(np.ones_like(u), np.cos(v)) * radii[2]

    # rotate data with eigenvector and center on mu
    a = np.kron(eigvec[:, 0], x)
    b = np.kron(eigvec[:, 1], y)
    c = np.kron(eigvec[:, 2], z)

    data = a + b + c
    N = data.shape[0]
    x = data[:, 0:N] + mean[0]
    y = data[:, N : N * 2] + mean[1]
    z = data[:, N * 2 :] + mean[2]

    ax.plot_surface(
        x, y, z, rstride=3, cstride=3, linewidth=0.1, alpha=alpha, color=color, **kwargs
    )

    r = radii.max()
    ax.set(
        xlabel="X",
        ylabel="Y",
        zlabel="Z",
        xlim=(-r + mean[0], r + mean[0]),
        ylim=(-r + mean[1], r + mean[1]),
        zlim=(-r + mean[2], r + mean[2]),
    )


def plot_cov3d_scatter(ax, mean, cov, count=1000, grid=40, rng=None):
    # get orientation, width, height of covariance ellipse
    o, w, h = covariance_ellipse(cov, 3)
    # rotate width and height to x, y axis
    wx = abs(w * math.cos(o) + h * math.sin(o)) * 1.2
    wy = abs(h * math.cos(o) - w * math.sin(o)) * 1.2

    # decentered
    w = max(wx, wy)
    minx = mean[0] - w
    maxx = mean[0] + w
    miny = mean[1] - w
    maxy = mean[1] + w

    xs = np.arange(minx, maxx, (maxx - minx) / grid)
    ys = np.arange(miny, maxy, (maxy - miny) / grid)
    xv, yv = np.meshgrid(xs, ys)

    multinorm = stats.multivariate_normal(mean, cov)
    x, y = multinorm.rvs(size=count, random_state=rng).T

    zs = np.array(
        [
            100.0 * multinorm.pdf(np.array([xx, yy]))
            for xx, yy in zip(np.ravel(xv), np.ravel(yv), strict=True)
        ]
    )
    zv = zs.reshape(xv.shape)

    ax.scatter(x, y, [0] * count, marker=".")

    x = mean[0]
    zs = np.array(
        [
            100.0 * multinorm.pdf(np.array([x, y]))
            for _, y in zip(np.ravel(xv), np.ravel(yv), strict=True)
        ]
    )
    zv = zs.reshape(xv.shape)
    ax.contour(xv, yv, zv, zdir="x", offset=minx - 1, cmap=cm.binary)

    y = mean[1]
    zs = np.array(
        [
            100.0 * multinorm.pdf(np.array([x, y]))
            for x, _ in zip(np.ravel(xv), np.ravel(yv), strict=True)
        ]
    )
    zv = zs.reshape(xv.shape)
    ax.contour(xv, yv, zv, zdir="y", offset=maxy, cmap=cm.binary)


def plot_cov3d_surface(ax, mean, cov, grid=40):
    # get orientation, width, height of covariance ellipse
    o, w, h = covariance_ellipse(cov, 3)
    # rotate width and height to x, y axis
    wx = abs(w * math.cos(o) + h * math.sin(o)) * 1.2
    wy = abs(h * math.cos(o) - w * math.sin(o)) * 1.2

    # decentered
    w = max(wx, wy)
    minx = mean[0] - w
    maxx = mean[0] + w
    miny = mean[1] - w
    maxy = mean[1] + w

    xs = np.arange(minx, maxx, (maxx - minx) / grid)
    ys = np.arange(miny, maxy, (maxy - miny) / grid)
    xv, yv = np.meshgrid(xs, ys)

    multinorm = stats.multivariate_normal(mean, cov)

    zs = np.array(
        [
            100.0 * multinorm.pdf(np.array([x, y]))
            for x, y in zip(np.ravel(xv), np.ravel(yv), strict=True)
        ]
    )
    zv = zs.reshape(xv.shape)

    ax.plot_surface(xv, yv, zv, rstride=1, cstride=1, cmap=cm.autumn)


def covariance_ellipse(cov, deviations=1):
    U, s, _ = np.linalg.svd(cov)
    orientation = math.atan2(U[1, 0], U[0, 0])
    width_radius = deviations * math.sqrt(s[0])
    height_radius = deviations * math.sqrt(s[1])

    if height_radius > width_radius:
        raise ValueError("width_radius must be greater than height_radius")

    return (orientation, width_radius, height_radius)


def plot_cov_ellipse(
    ax,
    mean,
    cov,
    stds=None,
    show_semiaxis=False,
    show_center=True,
    angle=1,
    edgecolor="darkslateblue",
    facecolor="green",
    alpha=0.2,
    label="",
    **line_kwargs,
):
    if stds is None:
        stds = [1]
    ellipse = covariance_ellipse(cov)

    angle = np.degrees(ellipse[0])
    width = ellipse[1] * 2.0
    height = ellipse[2] * 2.0

    for sd in stds:
        e = patches.Ellipse(mean, sd * width, sd * height, angle=angle)
        ax.add_patch(e)
        e.set(
            facecolor=facecolor,
            edgecolor=edgecolor,
            alpha=alpha,
            label=label,
            **line_kwargs,
        )

    x, y = mean
    if show_center:
        ax.scatter(x, y, marker="+", color=edgecolor)
    if show_semiaxis:
        a = ellipse[0]
        h, w = height / 4, width / 4
        ax.plot(
            [x, x + h * math.cos(a + math.pi / 2)],
            [y, y + h * math.sin(a + math.pi / 2)],
        )
        ax.plot([x, x + w * math.cos(a)], [y, y + w * math.sin(a)])


def multi_gaussian_product(mean1, cov1, mean2, cov2):
    cov1 = np.asarray(cov1)
    cov2 = np.asarray(cov2)
    mean1 = np.asarray(mean1)
    mean2 = np.asarray(mean2)

    sum_inv = np.linalg.inv(cov1 + cov2)
    mean = cov2 @ sum_inv @ mean1 + cov1 @ sum_inv @ mean2
    cov = cov1 @ sum_inv @ cov2

    return mean, cov


# ---------------------------------------------------------------- charts --


@chart("metric/cov3d")
def make_cov3d(
    *,
    mean=(0.3, 5.0, 10.0),
    cov=((1.0, 0.03, 0.2), (0.03, 4.0, 0.0), (0.2, 0.0, 16.1)),
    std=3,
    alpha=0.4,
    n=60,
    n_samples=1000,
    seed=42,
    title="3D Covariance Ellipsoid",
):
    """A 3-sigma covariance ellipsoid with a scatter of matching samples."""
    set_style()

    mu = list(mean)
    C = np.array([list(r) for r in cov], dtype=float)

    rng = np.random.default_rng(seed)
    sample = rng.multivariate_normal(mu, C, size=n_samples)

    fig = plt.figure()
    ax = fig.add_subplot(projection="3d")
    plot_3d_covariance(ax, mu, C, alpha=alpha, std=std, N=n)
    ax.scatter(sample[:, 0], sample[:, 1], zs=sample[:, 2])
    ax.set_title(title)
    return fig


@chart("metric/cov3d_scatter")
def make_cov3d_scatter(
    *,
    mean=(2.0, 7.0),
    cov=((8.0, 0.0), (0.0, 3.0)),
    count=1000,
    grid=40,
    seed=42,
    title="3D Covariance Scatter + Marginal Contours",
):
    """Scatter of a bivariate normal lifted to z=0 with projected marginal PDFs."""
    set_style()

    rng = np.random.default_rng(seed)
    fig = plt.figure()
    ax = fig.add_subplot(projection="3d")
    plot_cov3d_scatter(
        ax,
        list(mean),
        np.array([list(r) for r in cov], dtype=float),
        count=count,
        grid=grid,
        rng=rng,
    )
    ax.set(xlabel="X", ylabel="Y", title=title)
    return fig


@chart("metric/cov3d_surface")
def make_cov3d_surface(
    *,
    mean=(2.0, 17.0),
    cov=((10.0, 0.0), (0.0, 4.0)),
    grid=40,
    title="3D Gaussian PDF Surface",
):
    """The 100x bivariate-normal PDF rendered as a 3D surface."""
    set_style()

    fig = plt.figure()
    ax = fig.add_subplot(projection="3d")
    plot_cov3d_surface(
        ax, list(mean), np.array([list(r) for r in cov], dtype=float), grid=grid
    )
    ax.set(xlabel="X", ylabel="Y", title=title)
    return fig


@chart("metric/cov_ellipse")
def make_cov_ellipse(
    *,
    mean=(2, 7),
    cov=((2, 0), (0, 2)),
    stds=(1, 2, 3),
    edgecolor="darkslateblue",
    facecolor="green",
    alpha=0.2,
    title="Covariance Ellipse",
):
    """Covariance ellipse of a 2x2 matrix at several standard-deviation rings."""
    set_style()

    fig, ax = plt.subplots()
    plot_cov_ellipse(
        ax,
        list(mean),
        [list(r) for r in cov],
        stds=list(stds),
        edgecolor=edgecolor,
        facecolor=facecolor,
        alpha=alpha,
    )
    ax.set(xlabel="x", ylabel="y", title=title)
    return fig


@chart("metric/cov_prod")
def make_cov_prod(
    *,
    mean=(10, 10),
    cov_prior=((6, 0), (0, 6)),
    cov_likelihood=((2, 1.9), (1.9, 2)),
    title="Bayesian Gaussian Product",
):
    """Posterior = prior x likelihood for two Gaussians (ellipse overlays)."""
    set_style()

    c_prior = [list(r) for r in cov_prior]
    c_lik = [list(r) for r in cov_likelihood]
    c_post = multi_gaussian_product(list(mean), c_prior, list(mean), c_lik)[1]

    fig, ax = plt.subplots(figsize=(6, 4))
    plot_cov_ellipse(
        ax,
        list(mean),
        c_prior,
        edgecolor="k",
        facecolor="yellow",
        alpha=0.2,
        label="prior",
    )
    plot_cov_ellipse(
        ax,
        list(mean),
        c_lik,
        edgecolor="k",
        facecolor="green",
        alpha=0.5,
        label="likelihood",
    )
    plot_cov_ellipse(
        ax,
        list(mean),
        c_post,
        edgecolor="k",
        facecolor="navy",
        alpha=0.8,
        label="posterior",
    )
    ax.set(xlabel="x", ylabel="y", title=title)
    ax.legend()
    return fig


@chart("metric/entropy")
def make_entropy(
    *,
    n=10,
    p=0.75,
    x_max=10,
    rvs_size=200,
    seed=42,
    title="Discrete Entropy (empirical vs. true vs. uniform)",
):
    """Entropy of an empirical sample, the true binomial PMF and a uniform PMF."""
    set_style()

    rng = np.random.default_rng(seed)
    x = range(x_max)
    q = stats.binom(n, p)
    r = stats.randint(0, x_max)

    draws = list(q.rvs(rvs_size, random_state=rng))
    true_distribution = [draws.count(i) / rvs_size for i in x]

    q_pmf = q.pmf(x)
    r_pmf = r.pmf(x)

    fig, axes = plt.subplots(
        1, 3, figsize=(12, 4), sharey=True, constrained_layout=True
    )

    for dist, label, ax in zip(
        [true_distribution, q_pmf, r_pmf],
        ["true_distribution", "q", "r"],
        axes.flatten(),
        strict=True,
    ):
        ax.vlines(x, 0, dist, label=f"entropy = {stats.entropy(dist):.2f}")
        ax.set_title(label)
        ax.set_xticks(x)
        ax.legend(loc=2, handlelength=0)
    fig.suptitle(title)
    return fig


@chart("metric/sem")
def make_sem(
    *,
    size=100,
    mean_shift=5.0,
    seed=42,
    title="Standard Deviation vs. Standard Error of the Mean",
):
    """A sample with its ±SD and ±SEM bands, mean and explanatory arrows."""
    set_style()

    rng = np.random.default_rng(seed)
    x = rng.normal(size=size) + mean_shift

    std = np.std(x, ddof=1)
    sem = stats.sem(x)

    sd = np.mean(x) + std * np.r_[-1, 1]
    se = np.mean(x) + sem * np.r_[-1, 1]

    fig, ax = plt.subplots(figsize=(6, 4))

    ax.plot(x, ".", linestyle="None")
    ax.axhline(np.mean(x), color="orange")
    ax.axhline(sd[0], ls="--")
    ax.axhline(sd[1], ls="--")

    dashes = [20, 5]
    ax.axhline(se[0], ls="--", color="r").set_dashes(dashes)
    ax.axhline(se[1], ls="--", color="r").set_dashes(dashes)

    arrow = {
        "width": 0.25,
        "length_includes_head": True,
        "head_length": 0.2,
        "head_width": 1,
        "color": "k",
    }

    ax.arrow(10, np.mean(x), 0, std, **arrow)
    ax.arrow(10, np.mean(x), 0, -std, **arrow)
    ax.arrow(35, np.mean(x) - 5 * sem, 0, 4 * sem, **arrow)
    ax.arrow(35, np.mean(x) + 5 * sem, 0, -4 * sem, **arrow)

    ax.text(10, 5.5, " ± SD", fontsize="medium")
    ax.text(35, 5.2, " ± SEM", fontsize="medium")
    ax.annotate(
        text="mean",
        xy=(70, np.mean(x)),
        xycoords="data",
        fontsize="medium",
        xytext=(75, 5.5),
        textcoords="data",
        arrowprops={"facecolor": "black", "shrink": 0.05},
    )

    ax.set(xlabel="observation", ylabel="value", title=title)
    return fig
