import numpy as np
from scipy import stats


def sampleSize_oneGroup(d, α, β, σ=1) -> np.float16:
    n = np.round((stats.norm.ppf(1 - α / 2) + stats.norm.ppf(1 - β)) ** 2 * σ**2 / d**2)
    print(f"You need at least {int(n):d} subjects.")
    return n


def sampleSize_twoGroups(d, α, β, σ1=1.0, σ2=1.0) -> np.float16:
    n = np.round(
        (stats.norm.ppf(1 - α / 2) + stats.norm.ppf(1 - β)) ** 2
        * (σ1**2 + σ2**2)
        / d**2
    )
    print(f"You need at least {int(n):d} subjects.")
    return n


α, β = 0.05, 0.2
sampleSize_oneGroup(0.5, α, β)
print("-" * 30)
sampleSize_twoGroups(0.4, α, β, σ1=0.6, σ2=0.6)
