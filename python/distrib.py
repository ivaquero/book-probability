"""Probability distribution charts (discrete PMF, continuous PDF/CDF, 3D normal)."""

from __future__ import annotations

from itertools import combinations, product

import matplotlib.pyplot as plt
import numpy as np
from matplotlib import cm
from matplotlib.figure import Figure
from scipy import special, stats

from ._registry import chart
from ._style import set_style

# ---------------------------------------------------------------- helpers --


def _curve_chart(X, curves, *, ylabel, title, fill=False, legend_loc=None, extra=None):
    """Draw labelled curves on one axis; each curve is ``(y, label, plot_kwargs)``.

    ``extra`` is an optional ``(ax) -> None`` callback for reference curves
    (e.g. the Gaussian overlay in the Laplace charts) drawn after the family.
    Keeping the series explicit preserves each ``make_*`` signature, which is
    what ``params_of`` reads to expose --set overrides.
    """
    set_style()
    fig, ax = plt.subplots()
    for y, label, kw in curves:
        ax.plot(X, y, label=label, **kw)
        if fill:
            if "color" in kw:
                ax.fill_between(X, y, color=kw["color"], alpha=0.25)
            else:
                ax.fill_between(X, y, alpha=0.25)
    if extra is not None:
        extra(ax)
    ax.set(xlabel="X", ylabel=ylabel, title=title)
    if legend_loc is None:
        ax.legend()
    else:
        ax.legend(loc=legend_loc)
    return fig


# ---------------------------------------------------------------- charts --


@chart("distrib/bern_pmf")
def make_bern_pmf(
    *,
    ps=(0.1, 0.5, 0.8),
    alphas=(0.2, 0.2, 0.6),
    x_start=0,
    x_stop=26,
    x_step=1,
    title="Bernoulli Distribution",
) -> Figure:
    """Bar chart of the analytic Bernoulli PMF for several ``p`` values."""
    set_style()

    X = np.arange(x_start, x_stop, x_step)
    fig, ax = plt.subplots()

    for p, alpha in zip(ps, alphas, strict=True):
        y = stats.bernoulli(p=p).pmf(X)
        ax.bar(X, y, label=f"p={p}", alpha=alpha)

    ax.set(xlabel="X", ylabel="PMF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/beta_cdf")
def make_beta_cdf(
    *,
    a_params=(0.5, 1, 3),
    b_params=(0.8, 1, 3.5),
    alphas=(0.2, 0.4, 0.6),
    x_min=0,
    x_max=1,
    x_num=100,
    title="Beta Distribution",
) -> Figure:
    """CDF curves of the beta distribution for several ``(a, b)`` pairs."""
    X = np.linspace(x_min, x_max, x_num)
    curves = [
        (stats.beta(a, b).cdf(X), f"a = {a:2.1f}, b = {b:2.1f}", {"alpha": alpha})
        for a, b, alpha in zip(a_params, b_params, alphas, strict=True)
    ]
    return _curve_chart(X, curves, ylabel="CDF(X)", title=title, fill=True)


@chart("distrib/beta_pdf")
def make_beta_pdf(
    *,
    a_params=(0.5, 1, 3),
    b_params=(0.8, 1, 3.5),
    alphas=(0.2, 0.4, 0.6),
    x_min=0,
    x_max=1,
    x_num=100,
    title="Beta Distribution",
) -> Figure:
    """PDF curves of the beta distribution for several ``(a, b)`` pairs."""
    X = np.linspace(x_min, x_max, x_num)
    curves = [
        (stats.beta(a, b).pdf(X), f"a = {a:2.1f}, b = {b:2.1f}", {"alpha": alpha})
        for a, b, alpha in zip(a_params, b_params, alphas, strict=True)
    ]
    return _curve_chart(X, curves, ylabel="PDF(X)", title=title, fill=True)


@chart("distrib/bin_pmf")
def make_bin_pmf(
    *,
    ns=(10, 20, 20, 40),
    ps=(0.2, 0.1, 0.2, 0.2),
    alphas=(0.2, 0.4, 0.6, 0.8),
    x_start=0,
    x_stop=21,
    x_step=1,
    title="Binomial Distribution",
) -> Figure:
    """Bar chart of the analytic binomial PMF over ``(n, p)`` combinations."""
    set_style()

    X = np.arange(x_start, x_stop, x_step)
    fig, ax = plt.subplots()

    for n, p, alpha in zip(ns, ps, alphas, strict=True):
        y = stats.binom(n=n, p=p).pmf(X)
        ax.bar(X, y, label=f"N={n}, p={p}", alpha=alpha)

    ax.set(xlabel="x", ylabel="PMF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/categ_pmf")
def make_categ_pmf(
    *, n_trials=100, p=(0.2, 0.1, 0.7), seed=42, title="Categorical Distribution"
) -> Figure:
    """Scatter of ``n_trials`` categorical samples for a fixed probability vector."""
    set_style()

    def categorical(p, k):
        return p[k]

    x = np.arange(n_trials)

    rng = np.random.default_rng(seed)
    # ``Generator`` exposes ``integers`` (``randint`` was RandomState-only, and the
    # old high bound excluded the last category).
    y = [categorical(p, k=int(rng.integers(0, len(p)))) for _ in range(n_trials)]

    μ, σ = np.mean(y), np.std(y)

    fig, ax = plt.subplots()
    ax.scatter(x, y, label=rf"$μ={μ:.2f},\ σ={σ:.2f}$")
    ax.set(xlabel="trial", ylabel="probability", title=title)
    ax.legend()
    return fig


@chart("distrib/cauchy_pdf")
def make_cauchy_pdf(
    *,
    locs=(0, 1, 2),
    colors=("blue", "green", "orange"),
    alphas=(0.2, 0.2, 0.4),
    x_min=-10,
    x_max=10,
    x_num=100,
    title="Cauchy Distribution",
) -> Figure:
    """PDF curves of the Cauchy distribution for several ``loc`` values."""
    set_style()

    X = np.linspace(x_min, x_max, x_num)
    fig, ax = plt.subplots()

    for loc, color, alpha in zip(locs, colors, alphas, strict=True):
        y = stats.cauchy.pdf(X, loc=loc)
        ax.plot(X, y, label=f"loc={loc}", color=color, alpha=alpha)
        ax.fill_between(X, y, color=color, alpha=0.25)

    ax.set(xlabel="X", ylabel="PDF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/chi2_pdf")
def make_chi2_pdf(
    *,
    locs=(0.5, 1, 2.5),
    alphas=(0.4, 0.4, 0.6),
    x_min=0,
    x_max=10,
    x_num=100,
    title="$χ^2$ Distribution",
) -> Figure:
    """Line and fill plot of the analytic chi-squared PDF for several ``df`` values."""
    set_style()

    X = np.linspace(x_min, x_max, x_num)
    fig, ax = plt.subplots()

    for loc, alpha in zip(locs, alphas, strict=True):
        y = stats.chi2.pdf(X, df=loc)
        ax.plot(X, y, label=f"n={loc}", alpha=alpha)
        ax.fill_between(X, y, alpha=0.25)

    ax.set(xlabel="X", ylabel="PDF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/dirichlet_pdf")
def make_dirichlet_pdf(
    *,
    alpha_lists=((1, 1, 1), (1, 1, 3), (2, 2, 6), (2, 2, 2)),
    alphas=(0.3, 0.4, 0.5, 0.6),
    n_exp=1200,
    seed=42,
    title="Dirichlet Distribution",
) -> Figure:
    """Line chart of sampled Dirichlet PDF values for several alpha vectors."""
    set_style()

    # One generator for the whole chart. The old code re-seeded
    # ``np.random.default_rng(seed)`` inside ``sampling`` on every call, so all
    # ``n_exp`` draws were identical and each alpha vector collapsed to a flat
    # horizontal density line. Seeding once lets the draws actually vary.
    rng = np.random.default_rng(seed)

    def sampling(s=1):
        x = rng.integers(1, 100, size=(3, 1))
        return [s * (xi / sum(x)) for xi in x]

    def beta_function(α):
        a1, a2, a3 = α
        return (
            special.gamma(a1)
            * special.gamma(a2)
            * special.gamma(a3)
            / special.gamma(sum(α))
        )

    def dirichlet(x, α, n_trials):
        """
        :param x: list of [x[1,...,K], x[1,...,K], ...], shape is (n_trials, K)
        """
        c = 1 / beta_function(α)
        y = []
        for xn in x:
            prods = [xi ** (ai - 1) for xi, ai in zip(xn, α, strict=True)]
            y.append(np.prod(prods, initial=c))

        x = np.arange(n_trials)
        return x, y, np.mean(y), np.std(y)

    # Draw the simplex samples once; scoring the same points under each alpha
    # makes the four density curves directly comparable. ``dirichlet`` does not
    # mutate its input, so reusing ``samples`` across the loop is safe.
    samples = [sampling() for _ in range(n_exp)]

    fig, ax = plt.subplots()
    for ls, alpha in zip(alpha_lists, alphas, strict=True):
        α = np.array(ls)
        x, y, _, _ = dirichlet(samples, α, n_trials=n_exp)
        ax.plot(x, y, label=f"$α=({ls[0]}, {ls[1]}, {ls[2]})$", alpha=alpha)

    ax.set(title=title)
    ax.legend()
    return fig


@chart("distrib/expon_cdf")
def make_expon_cdf(
    *,
    locs=(0.5, 1, 2),
    alphas=(0.4, 0.4, 0.6),
    x_min=0,
    x_max=10,
    x_num=100,
    title="Exponential Distribution",
) -> Figure:
    """CDF curves of the exponential distribution for several ``loc`` values."""
    X = np.linspace(x_min, x_max, x_num)
    curves = [
        (stats.expon.cdf(X, loc=loc), f"loc={loc}", {"alpha": alpha})
        for loc, alpha in zip(locs, alphas, strict=True)
    ]
    return _curve_chart(X, curves, ylabel="CDF(X)", title=title)


@chart("distrib/expon_pdf")
def make_expon_pdf(
    *,
    locs=(0.5, 1, 2),
    alphas=(0.4, 0.4, 0.6),
    x_min=0,
    x_max=10,
    x_num=100,
    title="Exponential Distribution",
) -> Figure:
    """PDF curves of the exponential distribution for several ``loc`` values."""
    X = np.linspace(x_min, x_max, x_num)
    curves = [
        (stats.expon.pdf(X, loc=loc), f"loc={loc}", {"alpha": alpha})
        for loc, alpha in zip(locs, alphas, strict=True)
    ]
    return _curve_chart(X, curves, ylabel="PDF(X)", title=title, fill=True)


@chart("distrib/f_pdf")
def make_f_pdf(
    *,
    locs=(10, 40, 40),
    loc2s=(40, 20, 40),
    alphas=(0.4, 0.4, 0.6),
    x_min=0,
    x_max=10,
    x_num=100,
    title="F Distribution",
) -> Figure:
    """Line and fill plot of the analytic F PDF for several ``(dfn, dfd)`` values."""
    set_style()

    X = np.linspace(x_min, x_max, x_num)
    fig, ax = plt.subplots()

    for loc, loc2, alpha in zip(locs, loc2s, alphas, strict=True):
        y = stats.f.pdf(X, dfn=loc, dfd=loc2)
        ax.plot(X, y, label=f"n1={loc}, n2={loc2}", alpha=alpha)
        ax.fill_between(X, y, alpha=0.25)

    ax.set(xlabel="X", ylabel="PDF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/gamma_cdf")
def make_gamma_cdf(
    *,
    a_params=(5, 0.5, 1),
    scale_params=(0.5, 2, 5),
    alphas=(0.4, 0.4, 0.6),
    x_min=0,
    x_max=10,
    x_num=100,
    title="Gamma Distribution",
) -> Figure:
    """CDF curves of the gamma distribution for several ``(a, scale)`` pairs."""
    set_style()

    X = np.linspace(x_min, x_max, x_num)
    fig, ax = plt.subplots()

    for a, lam, alpha in zip(a_params, scale_params, alphas, strict=True):
        y = stats.gamma.cdf(X, a=a, scale=lam)
        ax.plot(X, y, label=f"a = {a:.1f}, λ = {lam:.1f}", alpha=alpha)
        ax.fill_between(X, y, alpha=0.25)

    ax.set(xlabel="X", ylabel="CDF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/gamma_pdf")
def make_gamma_pdf(
    *,
    a_params=(5, 0.5, 1),
    scale_params=(0.5, 2, 5),
    alphas=(0.4, 0.4, 0.6),
    x_min=0,
    x_max=10,
    x_num=100,
    title="Gamma Distribution",
) -> Figure:
    """PDF curves of the gamma distribution for several ``(a, scale)`` pairs."""
    set_style()

    X = np.linspace(x_min, x_max, x_num)
    fig, ax = plt.subplots()

    for a, lam, alpha in zip(a_params, scale_params, alphas, strict=True):
        y = stats.gamma.pdf(X, a=a, scale=lam)
        ax.plot(X, y, label=f"a = {a:.1f}, λ = {lam:.1f}", alpha=alpha)
        ax.fill_between(X, y, alpha=0.25)

    ax.set(xlabel="X", ylabel="PDF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/geom_pmf")
def make_geom_pmf(
    *,
    ps=(0.1, 0.5, 0.8),
    alphas=(0.2, 0.2, 0.6),
    x_start=0,
    x_stop=26,
    x_step=1,
    title="Geometric Distribution",
) -> Figure:
    """Bar chart of the analytic geometric PMF for several ``p`` values."""
    set_style()

    X = np.arange(x_start, x_stop, x_step)
    fig, ax = plt.subplots()

    for p, alpha in zip(ps, alphas, strict=True):
        y = stats.geom(p=p).pmf(X)
        ax.bar(X, y, label=f"p={p}", alpha=alpha)

    ax.set(xlabel="X", ylabel="PMF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/hgeom_pmf")
def make_hgeom_pmf(
    *,
    Ns=(10, 20, 20, 40, 40),
    Ms=(2, 4, 4, 16, 32),
    ms=(2, 2, 4, 16, 16),
    alphas=(0.2, 0.2, 0.4, 0.6, 0.6),
    x_start=0,
    x_stop=26,
    x_step=1,
    title="Hypergeometric Distribution",
) -> Figure:
    """Bar chart of the analytic hypergeometric PMF for several parameter sets."""
    set_style()

    fig, ax = plt.subplots()

    X = np.arange(x_start, x_stop, x_step)
    for N, M, m, alpha in zip(Ns, Ms, ms, alphas, strict=True):
        y = stats.hypergeom(N, M, m).pmf(X)
        ax.bar(X, y, label=f"N={N}, M={M}, m={m}", alpha=alpha)

    ax.set(xlabel="X", ylabel="PMF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/laplace_cdf")
def make_laplace_cdf(
    *,
    locs=(-1, 0, 0),
    scales=(1.5, 1, 0.5),
    colors=("blue", "green", "orange"),
    alphas=(0.4, 0.4, 0.6),
    x_min=-10,
    x_max=10,
    x_num=100,
    title="Laplace Distribution",
) -> Figure:
    """CDF curves of the Laplace distribution compared with a Gaussian."""
    X = np.linspace(x_min, x_max, x_num)
    curves = [
        (
            stats.laplace(loc=loc, scale=scale).cdf(X),
            f"μ={loc}, σ={scale}",
            {"color": color, "alpha": alpha},
        )
        for loc, scale, color, alpha in zip(locs, scales, colors, alphas, strict=True)
    ]
    extra = lambda ax: ax.plot(  # noqa: E731
        X, stats.norm.cdf(X), label="Gaussian", color="red", alpha=0.8
    )
    return _curve_chart(X, curves, ylabel="CDF(X)", title=title, extra=extra)


@chart("distrib/laplace_pdf")
def make_laplace_pdf(
    *,
    locs=(-1, 0, 0),
    scales=(1.5, 1, 0.5),
    colors=("blue", "green", "orange"),
    alphas=(0.4, 0.4, 0.6),
    x_min=-10,
    x_max=10,
    x_num=100,
    title="Laplace Distribution",
) -> Figure:
    """PDF curves of the Laplace distribution compared with a Gaussian."""
    X = np.linspace(x_min, x_max, x_num)
    curves = [
        (
            stats.laplace(loc=loc, scale=scale).pdf(X),
            f"μ={loc}, σ={scale}",
            {"color": color, "alpha": alpha},
        )
        for loc, scale, color, alpha in zip(locs, scales, colors, alphas, strict=True)
    ]
    extra = lambda ax: ax.plot(  # noqa: E731
        X, stats.norm.pdf(X), label="Gaussian", color="red", alpha=0.8
    )
    return _curve_chart(X, curves, ylabel="PDF(X)", title=title, fill=True, extra=extra)


@chart("distrib/multinom_pmf")
def make_multinom_pmf(
    *, n_trials_list=(20, 21, 22), title="Multinomial Distribution"
) -> Figure:
    """Scatter of analytic multinomial coefficients for several trial counts."""
    set_style()

    def probs(n_trials, pair):
        if sum(pair) == n_trials:
            # a, b, c = pair
            return special.factorial(n_trials) / np.prod(
                [special.factorial(i) for i in pair]
            )
        return None

    def multinomial(n_trials):
        pairs = [
            pair
            for pair in combinations(range(1, n_trials + 1), 3)
            if sum(pair) == n_trials
        ]
        y = [probs(n_trials, pair) for pair in pairs]
        x = np.arange(len(y))
        return x, y

    fig, ax = plt.subplots()
    for n_trials in n_trials_list:
        x, y = multinomial(n_trials)
        ax.scatter(x, y, label=f"$trial = {n_trials}$")

    ax.set(title=title)
    ax.legend()
    return fig


@chart("distrib/nbinom_pmf")
def make_nbinom_pmf(
    *,
    ns=(10, 20, 20, 40),
    ps=(0.8, 0.4, 0.8, 0.8),
    alphas=(0.2, 0.4, 0.6, 0.8),
    x_start=0,
    x_stop=26,
    x_step=1,
    title="Negative Binomial Distribution",
) -> Figure:
    """Bar chart of the analytic negative binomial PMF for several parameter sets."""
    set_style()

    X = np.arange(x_start, x_stop, x_step)
    fig, ax = plt.subplots()

    for n, p, alpha in zip(ns, ps, alphas, strict=True):
        y = stats.nbinom(n=n, p=p).pmf(X)
        ax.bar(X, y, label=f"n={n}, p={p}", alpha=alpha)

    ax.set(xlabel="X", ylabel="PMF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/nhgeom_pmf")
def make_nhgeom_pmf(
    *,
    Ns=(10, 20, 20, 40, 40),
    Ms=(2, 4, 4, 16, 32),
    rs=(2, 2, 4, 16, 16),
    alphas=(0.2, 0.2, 0.4, 0.6, 0.6),
    x_start=0,
    x_stop=26,
    x_step=1,
    title="Negative Hypergeometric Distribution",
) -> Figure:
    """Bar chart of the analytic negative hypergeometric PMF for several parameter sets."""
    set_style()

    fig, ax = plt.subplots()

    X = np.arange(x_start, x_stop, x_step)
    for N, M, r, alpha in zip(Ns, Ms, rs, alphas, strict=True):
        y = stats.nhypergeom(N, M, r).pmf(X)
        ax.bar(X, y, label=f"N={N}, M={M}, r={r}", alpha=alpha)

    ax.set(xlabel="X", ylabel="PMF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/norm3d")
def make_norm3d(
    *,
    xs=((1.0, 0.0), (2.0, 1.0), (2.0, 1.0), (5.0, 1.0)),
    ps=(
        ((1.0, 0.5), (0.5, 1.0)),
        ((1.0, 0.5), (0.5, 1.0)),
        ((1.0, 0.5), (0.5, 1.0)),
        ((1.0, 0.5), (0.5, 1.0)),
    ),
    x_range=(-5, 25),
    y_range=(-5, 5),
    n=75,
    elev=40.0,
    azim=230,
    title="3D Normal Distribution",
) -> Figure:
    """3D surface of summed multivariate normal PDFs."""
    set_style()

    xs = np.asarray(xs)
    ps = np.asarray(ps)

    x = np.linspace(x_range[0], x_range[1], n)
    y = np.linspace(y_range[0], y_range[1], n)
    xx, yy = np.meshgrid(x, y)
    zv = np.zeros((n, n))

    for mean, cov in zip(xs, ps, strict=True):
        multinorm = stats.multivariate_normal(mean, cov)
        zs = np.array(
            [
                multinorm.pdf(np.array([i, j]))
                for i, j in zip(np.ravel(xx), np.ravel(yy), strict=True)
            ]
        )
        zv += zs.reshape(xx.shape)

    fig = plt.figure()
    ax = fig.add_subplot(projection="3d")
    ax.plot_surface(
        xx,
        yy,
        zv,
        rstride=1,
        cstride=1,
        lw=0.5,
        edgecolors="#191919",
        antialiased=True,
        shade=True,
        cmap=cm.autumn,
    )
    ax.view_init(elev=elev, azim=azim)
    ax.set_title(title)
    return fig


@chart("distrib/norm_cdf")
def make_norm_cdf(
    *,
    locs=(-1, 0, 0),
    scales=(1, 1, 2),
    colors=("blue", "green", "orange"),
    alphas=(0.4, 0.4, 0.6),
    x_min=-10,
    x_max=10,
    x_num=100,
    title="Normal Distribution",
) -> Figure:
    """Overlaid normal CDF curves for several ``(loc, scale)`` pairs."""
    X = np.linspace(x_min, x_max, x_num)
    curves = [
        (
            stats.norm(loc=loc, scale=scale).cdf(X),
            f"μ={loc}, σ={scale}",
            {"color": color, "alpha": alpha},
        )
        for loc, scale, color, alpha in zip(locs, scales, colors, alphas, strict=True)
    ]
    return _curve_chart(X, curves, ylabel="CDF(X)", title=title)


@chart("distrib/norm_log_pdf")
def make_norm_log_pdf(
    *,
    x_start=-9,
    x_stop=1,
    x_num=1001,
    offset=1e-9,
    s=2,
    xlim=(-0.5, 6.0),
    figsize=(8, 6),
    title="Log-Normal Distribution",
) -> Figure:
    """Side-by-side log-normal PDF on linear and log-transformed x axes."""
    set_style()

    x = np.logspace(x_start, x_stop, x_num) + offset
    func = stats.lognorm(s)
    y = func.pdf(x)

    fig, axes = plt.subplots(
        1, 2, figsize=figsize, sharey=True, constrained_layout=True
    )

    axes[0].plot(x, y)
    axes[0].set(xlim=xlim, xlabel="X", ylabel="PDF(X)")

    axes[1].plot(np.log(x), y)
    axes[1].set(xlabel="log(X)")

    fig.suptitle(title)
    return fig


@chart("distrib/norm_multi_pdf")
def make_norm_multi_pdf(
    *,
    sigma_x1=1,
    sigma_x2s=(1, 2),
    rhos=(-0.9, -0.5, 0.0, 0.5, 0.9),
    xlim=(-8, 8),
    ylim=(-8, 8),
    yticks=(-5, 0, 5),
    figsize=(8, 6),
    title="Multivariate Normal Distribution",
) -> Figure:
    """Contour grid of bivariate normal PDFs over sigma and correlation values."""
    set_style()

    k, g = np.mgrid[-5:5:0.1, -5:5:0.1]

    pos = np.empty((*k.shape, 2))
    pos[:, :, 0], pos[:, :, 1] = k, g

    fig, ax = plt.subplots(
        len(sigma_x2s),
        len(rhos),
        sharex=True,
        sharey=True,
        figsize=figsize,
        constrained_layout=True,
    )

    for i, j in product(range(len(sigma_x2s)), range(len(rhos))):
        sigma_x2 = sigma_x2s[i]
        rho = rhos[j]
        cov = [
            [sigma_x1**2, sigma_x1 * sigma_x2 * rho],
            [sigma_x1 * sigma_x2 * rho, sigma_x2**2],
        ]
        rv = stats.multivariate_normal([0, 0], cov)
        ax[i, j].contour(k, g, rv.pdf(pos))
        ax[i, j].set(xlim=xlim, ylim=ylim, yticks=yticks)
        ax[i, j].plot(
            0, 0, label=f"$σ_{{x2}}$= {sigma_x2:3.2f} \n$ρ$= {rho:3.2f}", alpha=0
        )
        ax[i, j].legend()

    fig.text(0.5, -0.05, "x_1", ha="center")
    fig.text(-0.05, 0.5, "x_2", va="center", rotation=0)
    fig.suptitle(title)
    return fig


@chart("distrib/norm_pdf")
def make_norm_pdf(
    *,
    locs=(-1, 0, 0),
    scales=(1, 1, 2),
    colors=("blue", "green", "orange"),
    alphas=(0.4, 0.4, 0.6),
    x_min=-10,
    x_max=10,
    x_num=100,
    title="Normal Distribution",
) -> Figure:
    """Overlaid normal PDF curves for several ``(loc, scale)`` pairs."""
    X = np.linspace(x_min, x_max, x_num)
    curves = [
        (
            stats.norm(loc=loc, scale=scale).pdf(X),
            f"μ={loc}, σ={scale}",
            {"color": color, "alpha": alpha},
        )
        for loc, scale, color, alpha in zip(locs, scales, colors, alphas, strict=True)
    ]
    return _curve_chart(X, curves, ylabel="PDF(X)", title=title, fill=True)


@chart("distrib/poisson_pmf")
def make_poisson_pmf(
    *,
    lambdas=(1, 5, 10),
    alphas=(0.2, 0.2, 0.6),
    x_start=0,
    x_stop=26,
    x_step=1,
    title="Poisson Distribution",
) -> Figure:
    """Bar chart of the analytic Poisson PMF for several ``lambda`` values."""
    set_style()

    X = np.arange(x_start, x_stop, x_step)
    fig, ax = plt.subplots()

    for lam, alpha in zip(lambdas, alphas, strict=True):
        y = stats.poisson(mu=lam).pmf(X)
        ax.bar(X, y, label=f"λ={lam}", alpha=alpha)

    ax.set(xlabel="X", ylabel="PMF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/t_pdf")
def make_t_pdf(
    *,
    dfs=(1, 10, 100),
    alphas=(0.2, 0.2, 0.4),
    colors=("blue", "green", "orange"),
    x_min=-10,
    x_max=10,
    x_num=100,
    title="$t$ Distribution",
) -> Figure:
    """Line and fill plot of the analytic Student's t PDF for several ``df`` values."""
    set_style()

    X = np.linspace(x_min, x_max, x_num)
    fig, ax = plt.subplots()

    for df, color, alpha in zip(dfs, colors, alphas, strict=True):
        y = stats.t.pdf(X, df=df)
        ax.plot(X, y, label=f"n={df}", color=color, alpha=alpha)
        ax.fill_between(X, y, color=color, alpha=0.25)

    ax.set(xlabel="X", ylabel="PDF(X)", title=title)
    ax.legend()
    return fig


@chart("distrib/unif_cdf")
def make_unif_cdf(
    *,
    locs=(0, 0, 1, -1),
    scales=(1, 2, 2, 2),
    alphas=(0.4, 0.4, 0.6, 0.6),
    x_min=-4,
    x_max=4,
    x_num=100,
    title="Uniform Distribution",
) -> Figure:
    """CDF curves of the uniform distribution for several ``(loc, scale)`` pairs."""
    X = np.linspace(x_min, x_max, x_num)
    curves = [
        (
            stats.uniform(loc=loc, scale=scale).cdf(X),
            f"loc={loc}, scale={scale}",
            {"alpha": alpha},
        )
        for loc, scale, alpha in zip(locs, scales, alphas, strict=True)
    ]
    return _curve_chart(X, curves, ylabel="CDF(X)", title=title)


@chart("distrib/unif_pdf")
def make_unif_pdf(
    *,
    locs=(0, 0, 1, -1),
    scales=(1, 2, 2, 2),
    alphas=(0.4, 0.4, 0.6, 0.6),
    x_min=-4,
    x_max=4,
    x_num=100,
    title="Uniform Distribution",
) -> Figure:
    """PDF curves of the uniform distribution for several ``(loc, scale)`` pairs."""
    X = np.linspace(x_min, x_max, x_num)
    curves = [
        (
            stats.uniform(loc=loc, scale=scale).pdf(X),
            f"loc={loc}, scale={scale}",
            {"alpha": alpha},
        )
        for loc, scale, alpha in zip(locs, scales, alphas, strict=True)
    ]
    return _curve_chart(
        X, curves, ylabel="PDF(X)", title=title, fill=True, legend_loc="upper left"
    )


@chart("distrib/weibull_pdf")
def make_weibull_pdf(
    *, ks=(0.5, 1, 5), x_start=0, x_stop=2.5, x_step=0.01, title="Weibull Distribution"
) -> Figure:
    """Line plot of the analytic Weibull (minimum) PDF for several ``c`` values."""
    set_style()

    x = np.arange(x_start, x_stop, x_step)
    fig, ax = plt.subplots()

    for k in ks:
        y = stats.weibull_min(c=k)
        ax.plot(x, y.pdf(x), label=f"k = {k:0.1f}")

    ax.set(xlabel="X", ylabel="PDF(X)", title=title)
    ax.legend()
    return fig
