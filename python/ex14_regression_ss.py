import matplotlib.pyplot as plt
import numpy as np
from matplotlib.patches import Rectangle


def scatters(x):
    return 1 + 0.5 * x


x = np.r_[1.0, 2.0, 5.0, 6.0]
y = scatters(x) + np.r_[-0.1, 0.1, -0.5, 0.5]

reg = np.polyfit(x, y, 1)
x_fit = np.linspace(0.5, 6.5, 101)
y_fit = np.polyval(reg, x_fit)

fig, ax = plt.subplots(figsize=(10, 6))

ax.plot(x, y, "o")
ax.plot(x_fit, y_fit)

ax.set(xlim=[0, 7], ylim=[0, 6])
ax.set_aspect("equal")
ax.hlines(np.mean(y), 0, 7, lw=0.5)
ax.text(0.5, np.mean(y) + 0.1, r"$\bar{y}$", fontsize="medium")

for i in range(len(y)):
    width = np.mean(y) - y[i]
    rect = Rectangle((x[i], y[i]), width=width, height=width, facecolor="r", alpha=0.2)
    ax.add_patch(rect)

for i in range(len(y)):
    width = np.polyval(reg, x[i]) - y[i]
    rect = Rectangle((x[i], y[i]), width=width, height=width, facecolor="b", alpha=0.4)
    ax.add_patch(rect)
