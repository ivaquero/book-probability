import matplotlib.pyplot as plt
import numpy as np

x = np.r_[3, 1.5, 4, 6, 3, 2]
dx = np.r_[0.1, 0.3, 0.2, 0.2, 0.3, 0.25]
xs = x - dx
index = range(len(x))

_, ax = plt.subplots(figsize=(8, 4))

ax.plot(x, "o", ms=10, label="pre")
ax.plot(xs, "r*", ms=10, label="post")
ax.bar(index, dx, width=0.5, align="center", color="m", label="pre-post")

ax.axhline(0, ls="--")
ax.set(xlim=(-0.3, 5.3), ylim=(-0.2, 6.2), xlabel="Subject Nr", ylabel="Value")
ax.legend(loc="upper left")
