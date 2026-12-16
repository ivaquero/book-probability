import matplotlib.pyplot as plt
import numpy as np
from scipy import stats

_, ax = plt.subplots(1, 1)

np.random.default_rng(123)
loc, scale = [5, 5.3, 4.7], 0.1
n_size = 100

mean_list = []

for i in range(3):
    data = stats.norm(loc[i], scale).rvs(n_size)
    offset = i * n_size
    ax.plot(offset + np.arange(n_size), data, ".", ms=18)
    mean_list.append(np.mean(data))

ax.xaxis.set_ticks([50, 150, 250])
ax.set_xticklabels(["Group1", "Group2", "Group3"])
ax.yaxis.set_ticks([])
ax.set(title="Sum-Squares")

mean_mean = np.mean(mean_list)
ax.axhline(mean_mean, color="#999999")
ax.plot([80, 220], [mean_list[1], mean_list[1]], "#999999")
ax.plot([80, 120], [mean_list[1] + 0.2, mean_list[1] + 0.2], "#999999")

arrow = {
    "width": 0.05,
    "length_includes_head": True,
    "head_length": 0.02,
    "head_width": 2.5,
    "color": "k",
}

d_mean = mean_list[1] - mean_mean

ax.arrow(90, mean_list[1], 0, 0.2, **arrow)
ax.arrow(90, mean_list[1] + 0.2, 0, -0.2, **arrow)
ax.arrow(210, mean_list[1] - d_mean, 0, d_mean, **arrow)
ax.arrow(210, mean_list[1], 0, -d_mean, **arrow)
ax.text(225, (mean_mean + mean_list[1]) / 2.0, "$SS_{Treatment}$", fontsize="medium")
ax.text(75, mean_list[1] + 0.1, "$SS_{Error}$", ha="right", fontsize="medium")
