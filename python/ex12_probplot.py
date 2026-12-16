import matplotlib.pyplot as plt
import numpy as np
from scipy import stats

np.random.default_rng(42)
n_size = 100
x = np.linspace(0, 10, n_size)

λ = 3
chi2 = stats.chi2(λ)
y = chi2.pdf(x)

_, axes = plt.subplots(1, 2, figsize=(8, 4))

axes[0].plot(x, y)
axes[0].set(xlabel="X", ylabel="PDF(X)", title="chi2(x), λ=3")

data = chi2.rvs(n_size)
_ = stats.probplot(data, plot=axes[1])
