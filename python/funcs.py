"""Function curve charts (sigmoid, logit / odds)."""

from __future__ import annotations

import matplotlib.pyplot as plt
import numpy as np
from matplotlib.figure import Figure
from scipy.special import expit as logistic

from ._registry import chart
from ._style import set_style

# ---------------------------------------------------------------- charts --


@chart("funcs/logit_odds")
def make_func_logit_odds(
    *,
    p_min=0.01,
    p_max=0.99,
    p_num=201,
    odds_color="blue",
    logit_color="orange",
    title="Logit and Odds vs Probability",
) -> Figure:
    """Odds on a linear left axis, logit on a linear right axis."""
    set_style()

    p = np.linspace(p_min, p_max, p_num)
    odds = p / (1 - p)
    logit = np.log(odds)

    fig, ax_odds = plt.subplots(figsize=(7, 4))
    ax_odds.plot(p, odds, color=odds_color)
    ax_odds.set(
        xlabel="probability",
        xlim=(p_min, p_max),
        ylabel="odds",
        ylim=(0, odds[-1]),
        title=title,
    )
    ax_odds.tick_params(axis="y", labelcolor=odds_color)

    ax_logit = ax_odds.twinx()
    ax_logit.plot(p, logit, color=logit_color)
    ax_logit.set_ylabel("logit")
    ax_logit.set_ylim(logit.min(), logit.max())
    ax_logit.tick_params(axis="y", labelcolor=logit_color)
    return fig


@chart("funcs/sigmoid")
def make_sigmoid(
    *, z_min=-8.0, z_max=8.0, z_num=50, color="blue", title="Sigmoid"
) -> Figure:
    """Logistic (sigmoid) curve ``logistic(z) = 1 / (1 + exp(-z))``."""
    set_style()

    z = np.linspace(z_min, z_max, z_num)
    fig, ax = plt.subplots()

    ax.plot(z, logistic(z), color=color)
    ax.set(xlabel="z", ylabel="logistic(z)", title=title)
    return fig
