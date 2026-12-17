"""Figures imported from the statistics notes, not drawn by ``@chart``.

Chapters 11-16 cite diagrams that came from ``stats/`` (flowcharts, QQ plots,
hand-drawn guides), and the mock-experiment appendix cites hand-made exercise
figures. They ship in ``images/`` but have no ``make_*`` function.
:func:`python._align.audit` treats these exact paths as known static assets:
citing them is legal, deleting one is still an error, and any *other*
unregistered PNG remains an orphan.

To add another imported figure, put its repo-relative path here and commit the
PNG under ``images/``. Prefer a real ``@chart`` whenever the figure can be
reproduced from code.
"""

STATIC_ASSETS = frozenset(
    {
        "images/charts/chart-selection-guide.png",
        "images/distrib/chi2-density-qqplot.png",
        "images/distrib/lognormal-density-logscale.png",
        "images/distrib/normal-pdfcdf-at0.png",
        "images/distrib/t-normal-outliers.png",
        "images/exercises/pallet-profit.png",
        "images/exercises/taxi-repair.png",
        "images/inference/anova-sum-squares.png",
        "images/inference/anova-test-flowchart.png",
        "images/inference/correlation-method-flowchart.png",
        "images/inference/ks-normalcdf-ecdf.png",
        "images/inference/nonparametric-test-flowchart.png",
        "images/inference/paired-prepost-diff.png",
        "images/inference/typei-error-power.png",
        "images/regression/covariance-condition-number.png",
        "images/regression/least-squares-fit.png",
        "images/trials/normal-empirical-rule.png",
        "images/trials/population-sample-stat.png",
        "images/trials/uniform-sample-mean.png",
    }
)
