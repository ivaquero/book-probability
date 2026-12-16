#import "lib/lib.typ": *
#show: chapter-style.with(title: "参数检验", info: info)

本章先处理正态性这一前提：经验分布函数、概率图与 Shapiro-Wilk、KS 系检验；随后按单样本、配对双样本、独立双样本的顺序给出 _Z_ 与 _t_ 检验；再讨论方差齐性与相关性检验；最后以单因素与双因素方差分析收尾。

= 正态性检验

== 经验分布函数

设$x_1, x_2, ⋯ x_n$为总体$X$的一个样本，令$f(x)$为其中不大于$x$的随机变量的个数，定义经验分布函数为

$ F_n(x) = 1 / n f(x), x ∈ ℝ $

一般地，先将样本值$x_1, x_2, ⋯ x_n$进行升序排列，并重新编号，则经验分布函数的观测值为

$
  F_n(x) = cases(
    0, quad & x < x_(1),
    k / n, quad & x_k < x < x_(k + 1),
    1, quad & x > x_(n),
  )
$

#tip[
  1933 年，Glivenko（Валери Іванович Глущенко, 1897-1940）证明，当$n → +∞$，$F_n(x) = F(x)$。
]

== 概率图

存在许多图形方法，用于通过将它们的分位数或密切相关的参数相互比较来比较两个概率分布：

- QQ-Plots：给定数据集的分位数相对于参考分布的分位数绘制，通常是标准。
- PP-Plots：根据参考分布的 CDF 绘制给定数据集的 CDF。
- 概率图：绘制给定数据集的有序值与参考分布的分位数。

#code(
  "np.random.default_rng(42)
n_size = 100
x = np.linspace(0, 10, n_size)

λ = 3
chi2 = stats.chi2(λ)
y = chi2.pdf(x)

_, axes = plt.subplots(1, 2, figsize=(8, 4))

axes[0].plot(x, y)
axes[0].set(xlabel=\"X\", ylabel=\"PDF(X)\", title=\"chi2(x), λ=3\")

data = chi2.rvs(n_size)
_ = stats.probplot(data, plot=axes[1])",
)

#figure(
  image("images/distrib/chi2-density-qqplot.png", width: 75%),
  caption: [chi-square-density.qq.plot],
)

== Shapiro-Wilk W 检验

Shapiro-Wilk W 检验取决于观察的顺序统计量之间的协方差矩阵，适用于小样本场合$(n ⩽ 50)$。是最常用的快速正态性检验方法。

- H₀: 样本服从高斯分布

== KS 检验系

=== KS 检验

Kolmogorov-Smirnov 检验通过比较容量为$n$的经验分布函数$F_n(x)$与给定分布函数$F_0(x)$的间隔，构造统计量$D$为两个分布函数的间隔最大值，来推断该样本是否来自给定分布函数的总体。适用于连续分布的独立样本。

#code(
  "loc, scale = 0, 1
alpha = [0.2, 0.2, 0.1]
colors = [\"red\", \"orange\", \"yellow\"]

_, ax = plt.subplots()

func = stats.norm(loc, scale)
X = np.linspace(-3, 3, 100)
y = func.pdf(X)

ax.plot(X, y, color=\"r\", alpha=alpha[2])

for i in range(3):
    start = loc - scale * (i + 1)
    end = loc + scale * (i + 1)
    y_fall = func.cdf(end) - func.cdf(start)

    X_dist = X[end >= X][X[end >= X] >= start]
    y_dist = func.pdf(X_dist)
    ax.fill_between(
        X_dist,
        y_dist,
        color=colors[i],
        alpha=alpha[i],
        label=f\"i = {i + 1}, % = {round(y_fall, 3)}\",
    )

ax.set(xlim=(-3, 3), ylim=(0, 0.45), title=\"Percentage of X falling between $i$ σ\")
ax.legend()",
)

#code("<matplotlib.legend.Legend at 0x12b95d400>", lang: "text")

#figure(
  image("images/inference/ks-normalcdf-ecdf.png", width: 75%),
  caption: [ks-distance-normal.cdf.ecdf],
)

=== Lilliefors 检验

KS 检验的改进，用于一般的正态性检验，通过量化样本的经验分布函数（ECDF）与参考分布的累积分布函数（CDF）之间的距离，或两个样本的经验分布函数之间的距离，即用样本均值和标准差代替总体的期望和标准差，然后再用 K-S 正态性检验法，步骤相同。

#tip[
  KS 检验只能检验是否一个样本来自于一个已知样本，而 Lilliefors 检验可检验是否来自未知总体。
]

=== AD 检验

与 K-S 检验相比，Anderson-Darling 检验度量经验累积概率和理论累积概率之差的方法显得更加自然。同 KS 检验一样，可进行对多种分布相似性的检验。可以检验的分布包括 `['norm', 'expon', 'logistic', 'gumbel', 'gumbel_l', 'gumbel_r', 'extreme1']`。

$ z = n integral_(-∞)^∞ [F_n(x) - F(x)]^2 w(x) f(x) dd(x) $

$ A^2 = -n - sum (2 i - 1) / n [ln F(Y_i) + ln(1 - F(Y_(n + 1 - i)))] $

其中，$Y_i = (X_i - hat(μ)) / hat(σ)$

= 显著性检验

== 单样本

- $σ^2$已知（_Z_ 检验）

$ Z = (X̂ - μ) / (σ / sqrt(n)) $

#tip[
  分母为分布跨度，跨度越小则统计量越大，越有可能拒绝 H₀。
]

$μ$的$1 - α$置信区间

$ P{|z| < z_(α / 2)} ⇒ (macron(X) ± z_(α / 2) σ / sqrt(n)) $

- $σ^2$ 未知（_t_ 检验）

由 _Z_ 统计量、$χ^2$分布和 _t_ 分布定义

$ ((macron(X) - μ) / (σ / sqrt(n))) / sqrt(((n - 1) S^2 / σ^2) / (n - 1)) ∼ 𝒩(0, 1) / sqrt(χ^2(n - 1) / (n - 1)) $

化简左边的式子，可得

$ (macron(X) - μ) / (S / sqrt(n)) ∼ t(n - 1) $

$μ$的$1 - α$置信区间

$ P{|t| < t_(α / 2, n - 1)} ⇒ (macron(X) ± t_(α / 2, n - 1) S / sqrt(n)) $

#tip[
  当$σ$未知，可用极差 × 0.25 近似
]

== 配对双样本

在两组相互比较中，必须区分两个案例。将在不同时间从同一受试者记录的两个值相互比较。例如，学生进入小学和第一年后的身高，以检查他们是否已经成长（每个小学生身高相互独立）。由于我们只对第一次和第二次测量中每个受试者的差异感兴趣，因此该检验称为配对$t$检验，相当于均值差异的单样本$t$检验。

由上，设身高变化由同一因素引起，即认为身高差来自同一分布$𝒩(μ_D, σ_D)$，则

$ t = macron(D) / (S_d / sqrt(n)) $

其中，$macron(D)$为样本差均值，$S_d$为样本差的样本方差

#code(
  "x = np.r_[3, 1.5, 4, 6, 3, 2]
dx = np.r_[0.1, 0.3, 0.2, 0.2, 0.3, 0.25]
xs = x - dx
index = range(len(x))

_, ax = plt.subplots(figsize=(8, 4))

ax.plot(x, \"o\", ms=10, label=\"pre\")
ax.plot(xs, \"r*\", ms=10, label=\"post\")
ax.bar(index, dx, width=0.5, align=\"center\", color=\"m\", label=\"pre-post\")

ax.axhline(0, ls=\"--\")
ax.set(xlim=(-0.3, 5.3), ylim=(-0.2, 6.2), xlabel=\"Subject Nr\", ylabel=\"Value\")
ax.legend(loc=\"upper left\")",
)

#code("<matplotlib.legend.Legend at 0x12bb11940>", lang: "text")

#figure(
  image("images/inference/paired-prepost-diff.png", width: 75%),
  caption: [paired-pre-post.difference.plot],
)

== 独立双样本

- $σ_1, σ_2$已知

构造 _Z_ 统计量

$ Z = (macron(X)_1 - macron(X)_2) / sqrt(σ_1^2 / n_1 + σ_2^2 / n_2) ∼ 𝒩(0, 1) $

$μ_1 - μ_2$的$1 - α$置信区间

$ (macron(X)_1 - macron(X)_2 ± z_(α / 2) sqrt(σ_1^2 / n_1 + σ_2^2 / n_2)) $

- $σ_1, σ_2$未知，但相等

由于往往不能确定方差是否相等，故需要先进行方差齐性检验，即 _F_ 检验。

由

$ macron(X)_1 - macron(X)_2 ∼ 𝒩(μ_1 - μ_2, σ^2 / n_1 + σ^2 / n_2) $

构造 _t_ 统计量

$ (macron(X)_1 - macron(X)_2) / (S_w sqrt(1 / n_1 + 1 / n_2)) ∼ t(n_1 + n_2 - 2) $

其中，$S_w = sqrt(((n_1 - 1) S_1^2 + (n_2 - 1) S_2^2) / (n_1 + n_2 - 2))$ 为合并标准差（pooled standard deviation）。

$μ_1 - μ_2$的$1 - α$置信区间

$ (macron(X)_1 - macron(X)_2 ± t_(α / 2, n_1 + n_2 - 2) S_w sqrt(1 / n_1 + 1 / n_2)) $

- $σ_1, σ_2$未知，但不等

$ t = (macron(X)_1 - macron(X)_2) / sqrt(S_1^2 / n_1 + S_2^2 / n_2) $

使用 Satterthwaite 近似，使用自由度为下式的 _t_ 分布

$ d f = (S_1^2 / n_1 + S_2^2 / n_2)^2 / ((S_1^2 / n_1)^2 / (n_1 - 1) + (S_2^2 / n_2)^2 / (n_2 - 1)) $

= 相关性检验

也叫方差相等检验。用于检验两组样本是否独立。

== 单样本

$χ^2$检验用途非常广，它在分类资料统计推断中的应用，包括：两个率或两个构成比比较的检验；多个构成比比较的检验以及分类资料的相关分析等。

#tip[
  在大数据运营场景中，通常用在某个变量（或特征）值是否和因变量有显著关系。
]

由定义

$ χ^2 = (n - 1) S^2 / σ^2 = sum (X_i macron(X))^2 / σ^2 ∼ χ^2(n - 1) $

$σ^2$的$1 - α$置信区间

$
  P{χ^2_(1 - α / 2, n - 1) < χ^2 < χ^2_(α / 2, n - 1)} ⇒ ((n - 1) S^2 / χ^2_(α / 2, n - 1), (n - 1) S^2 / χ^2_(1 - α / 2, n - 1))
$

== 双样本

H₀: 样本间是相互独立的。

构造 _F_ 统计量

$ (S_1^2 / S_2^2) / (σ_1 / σ_2^2) ∼ "F"(n_1 - 1, n_2 - 1) $

$σ_1^2 / σ_2^2$的$1 - α$置信区间

$
  P{F^2_(1 - α / 2, n_1 - 1, n_2 - 2) < F < F^2_(α / 2, n_1 - 1, n_2 - 2)} ⇒ ((S_1^2 / S_2^2) / F^2_(α / 2, n_1 - 1, n_2 - 2), (S_1^2 / S_2^2) / F^2_(1 - α / 2, n_1 - 1, n_2 - 2))
$

== 多样本

- Bartlett 检验：用于正态数据的方差齐次检验
- Levene 检验：用于非正态数据的方差齐次检验。其既可用于检验两总体方差齐性，也可用于检验多个总体的方差齐性。
- Fligner-Killeen 检验：用于同分布数据的方差齐次检验，与分布无关

= 单因素方差分析

== 基本思想

方差分析（Analysis of Variance，ANOVA）由英国统计与遗传学家 Ronald A. Fisher（1890 ～ 1962）发明，用于两个及两个以上*样本*均数差的显著性检验。

ANOVA 的思想是将方差分解为组内方差和组间方差，并观察这些分布是否与整个样本来自同一分布的零假设相匹配。区分不同分组的变量通常称为因子（factor）或处理（treatment）。对一个因子进行的分析，称为单因素方差分析（one-way ANOVA）。

#tip[
  注意，使用 ANOVA，在每个分析组中拥有完全相同数量的样本非常重要，同时要保证*总体方差相等*。
]

#figure(
  image("images/inference/anova-test-flowchart.png", width: 75%),
  caption: [anova-test-selection.flowchart],
)

设样本有$k$个分组，受到同一因素 _A_ 影响，因素 _A_ 有$n_j$个水平，样本个数$n = k dot n_j$，可得样本方差（也叫均方）

$ std^2 = 1 / d f_T sum (X_(i j) - X̂)^2 "SS"_T / d f_T $

其中，$"SS"_T$为总偏差平方和，$d f_T$为总自由度。

$ "SS"_T = "SS"_A + "SS"_E $

$ d f_T = d f_A + d f_E $

- H₀: $𝔼["MS"_A] = σ^2$
- 拒绝条件：$F > F_α$

#figure(
  table(
    columns: 5,
    align: center + horizon,
    inset: 0.6em,
    stroke: table-three-line(rgb("000")),
    table.header([方差来源], [平方和], [自由度], [均方], [F 值]),

    [因素 A（组间）], [$"SS"_A$], [$k - 1$], [$"SS"_A / (k - 1)$], [$"MS"_A / "MS"_E$],
    [误差（组内）], [$"SS"_E$], [$n - k$], [$"SS"_E / (n - k)$], [],
    [总和], [$"SS"_T$], [$n - 1$], [], [],
  ),
  caption: [单因素方差分析表],
)

#tip[
  $F$值即为组间方差与组内方差的比值。组间的差异越大，$F$值越大，越可能拒绝 H₀。
]

#code("data = pd.read_csv(\"data/altman_910.txt\", sep=\",\", names=[\"value\", \"treatment\"])

data.head()")

#code(
  "<div>
<style scoped>
    .dataframe tbody tr th:only-of-type {
        vertical-align: middle;
    }

.dataframe tbody tr th {
    vertical-align: top;
}

.dataframe thead th {
    text-align: right;
}

</style>
<table border=\"1\" class=\"dataframe\">
  <thead>
    <tr style=\"text-align: right;\">
      <th></th>
      <th>value</th>
      <th>treatment</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <th>0</th>
      <td>243</td>
      <td>1</td>
    </tr>
    <tr>
      <th>1</th>
      <td>251</td>
      <td>1</td>
    </tr>
    <tr>
      <th>2</th>
      <td>275</td>
      <td>1</td>
    </tr>
    <tr>
      <th>3</th>
      <td>291</td>
      <td>1</td>
    </tr>
    <tr>
      <th>4</th>
      <td>347</td>
      <td>1</td>
    </tr>
  </tbody>
</table>
</div>",
  lang: "text",
)

#code("model = smf.ols(\"value~C(treatment)\", data).fit()
res = anova_lm(model)

print(res)")

#code(
  "                df        sum_sq      mean_sq         F    PR(>F)
C(treatment)   2.0  15515.766414  7757.883207  3.711336  0.043589
Residual      19.0  39716.097222  2090.320906       NaN       NaN",
  lang: "text",
)

#code(
  "_, ax = plt.subplots(1, 1)

np.random.default_rng(123)
loc, scale = [5, 5.3, 4.7], 0.1
n_size = 100

mean_list = []

for i in range(3):
    data = stats.norm(loc[i], scale).rvs(n_size)
    offset = i * n_size
    ax.plot(offset + np.arange(n_size), data, \".\", ms=18)
    mean_list.append(np.mean(data))

ax.xaxis.set_ticks([50, 150, 250])
ax.set_xticklabels([\"Group1\", \"Group2\", \"Group3\"])
ax.yaxis.set_ticks([])
ax.set(title=\"Sum-Squares\")

mean_mean = np.mean(mean_list)
ax.axhline(mean_mean, color=\"#999999\")
ax.plot([80, 220], [mean_list[1], mean_list[1]], \"#999999\")
ax.plot([80, 120], [mean_list[1] + 0.2, mean_list[1] + 0.2], \"#999999\")

arrow = {
    \"width\": 0.05,
    \"length_includes_head\": True,
    \"head_length\": 0.02,
    \"head_width\": 2.5,
    \"color\": \"k\",
}

d_mean = mean_list[1] - mean_mean

ax.arrow(90, mean_list[1], 0, 0.2, **arrow)
ax.arrow(90, mean_list[1] + 0.2, 0, -0.2, **arrow)
ax.arrow(210, mean_list[1] - d_mean, 0, d_mean, **arrow)
ax.arrow(210, mean_list[1], 0, -d_mean, **arrow)
ax.text(225, (mean_mean + mean_list[1]) / 2.0, \"$SS_{Treatment}$\", fontsize=\"medium\")
ax.text(75, mean_list[1] + 0.1, \"$SS_{Error}$\", ha=\"right\", fontsize=\"medium\")",
)

#code("Text(75, 5.402394513015116, '$SS_{Error}$')", lang: "text")

#figure(
  image("images/inference/anova-sum-squares.png", width: 75%),
  caption: [anova-sum-squares.diagram],
)

#tip[
  注意区别，样本与因素，双样本 ANOVA：$t_"val"^2 = F_"val"$
]

#code("galton = pd.read_csv(\"data/galton.csv\")
galton.head()")

#code(
  "<div>
<style scoped>
    .dataframe tbody tr th:only-of-type {
        vertical-align: middle;
    }

.dataframe tbody tr th {
    vertical-align: top;
}

.dataframe thead th {
    text-align: right;
}

</style>
<table border=\"1\" class=\"dataframe\">
  <thead>
    <tr style=\"text-align: right;\">
      <th></th>
      <th>family</th>
      <th>father</th>
      <th>mother</th>
      <th>sex</th>
      <th>height</th>
      <th>nkids</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <th>0</th>
      <td>1</td>
      <td>78.5</td>
      <td>67.0</td>
      <td>M</td>
      <td>73.2</td>
      <td>4</td>
    </tr>
    <tr>
      <th>1</th>
      <td>1</td>
      <td>78.5</td>
      <td>67.0</td>
      <td>F</td>
      <td>69.2</td>
      <td>4</td>
    </tr>
    <tr>
      <th>2</th>
      <td>1</td>
      <td>78.5</td>
      <td>67.0</td>
      <td>F</td>
      <td>69.0</td>
      <td>4</td>
    </tr>
    <tr>
      <th>3</th>
      <td>1</td>
      <td>78.5</td>
      <td>67.0</td>
      <td>F</td>
      <td>69.0</td>
      <td>4</td>
    </tr>
    <tr>
      <th>4</th>
      <td>2</td>
      <td>75.5</td>
      <td>66.5</td>
      <td>M</td>
      <td>73.5</td>
      <td>4</td>
    </tr>
  </tbody>
</table>
</div>",
  lang: "text",
)

#code(
  "f_val, p_val = stats.f_oneway(galton[\"father\"], galton[\"mother\"])
t_val, p_val_t = stats.ttest_ind(galton[\"father\"], galton[\"mother\"])

print(f\"from the t-test, t² = {t_val**2:5.3f}\\nfrom the F-test, F = {f_val:5.3f}\")

np.testing.assert_almost_equal(t_val**2, f_val)",
)

#code("from the t-test, t² = 2083.481
from the F-test, F = 2083.481", lang: "text")

=== 平方和

- 处理平方和（处理值对总均值的偏差平方和）

$ "SS"_A = sum_(j=1)^k sum_(i=1)^(n_j) (macron(X)_(⋅ j) - X̂)^2 = sum_(j=1)^k n_j X̂_(⋅ j)^2 $

- 误差平方和（观测值对处理值对偏差平方和）

$ "SS"_E = sum_(j=1)^k sum_(i=1)^(n_j) (X_(i j) - macron(X)_(⋅ j))^2 $

=== 多重比较

ANOVA 只能判断总体中的不同处理间是否有显著差异，但若想具体到各处理间的显著性差异有几种，还需进行多重比较。其中，Tukey 检验最常用，Bonferroni _t_ 检验法最严格，$"LSD"_α$法最宽松。

- Tukey 检验：有时也称为 Tukey 诚实显着性差异检验（HSD），用于控制多个比较中的$α$。它基于 _t_ 分布化的范围。

- Dunnett-t 检验：适用于$k-1$个实验组与对照组均数的比较。

- Bonferroni-t 校正法：Tukey 的 _t_ 范围检验（HSD）是特定于所有 _{k}_ 个独立样本对的比较的检验。但，我们可对所有对进行 _t_ 检验，计算 p 值并对多个检验问题应用其中一个 p 值校正。Bonferroni-t 校正法通过对每次检验的显著性水平进行调整，使总$α$控制在给定水平以下。

- Holm 校正法：也称 Holm-Bonferroni 方法，依次将最小 p 值与在每次检验中减少的$α$进行比较。例如，若有三组（三个比较），这意味着第一个 p 值在 0.05 / 3 水平（0.017）检验，第二个在 0.05 / 2 水平（0.025）检验，第三个在 0.05 / 1 水平（0.05）。

= 双因素方差分析

== 等重复双因素

设样本受两个因素影响，其中因素$𝑨$有$r$个水平，因素 B 有$s$个水平，每对$(A_i, B_j)$有$t$个观测值。也叫等重复双因素方差分析。

$ "SS"_T = "SS"_A + "SS"_B + "SS"_(A B) + "SS"_E $

H₀

- $H_01: 𝔼["MS"_A] = σ^2$
- $H_02: 𝔼["MS"_B] = σ^2$
- $H_03: 𝔼["MS"_(A B)] = σ^2$

拒绝条件：$F > F_α$

#figure(
  table(
    columns: 5,
    align: center + horizon,
    inset: 0.6em,
    stroke: table-three-line(rgb("000")),
    table.header([方差来源], [平方和], [自由度], [均方], [F 值]),

    [因素 A], [$"SS"_A$], [$r - 1$], [$"SS"_A / (r - 1)$], [$"MS"_A / "MS"_E$],
    [因素 B], [$"SS"_B$], [$s - 1$], [$"SS"_B / (s - 1)$], [$"MS"_B / "MS"_E$],
    [交互作用], [$"SS"_(A B)$], [$(r - 1)(s - 1)$], [$"SS"_(A B) / ((r - 1)(s - 1))$], [],
    [误差], [$"SS"_E$], [$r s (t - 1)$], [$"SS"_E / (r s (t - 1))$], [],
    [总和], [$"SS"_T$], [$r s t - 1$], [], [],
  ),
  caption: [等重复双因素方差分析表],
)

#code("data = pd.read_csv(\"data/altman_126.txt\", sep=\",\", names=[\"hs\", \"fetus\", \"observer\"])

data.head()")

#code(
  "<div>
<style scoped>
    .dataframe tbody tr th:only-of-type {
        vertical-align: middle;
    }

.dataframe tbody tr th {
    vertical-align: top;
}

.dataframe thead th {
    text-align: right;
}

</style>
<table border=\"1\" class=\"dataframe\">
  <thead>
    <tr style=\"text-align: right;\">
      <th></th>
      <th>hs</th>
      <th>fetus</th>
      <th>observer</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <th>0</th>
      <td>14.3</td>
      <td>1</td>
      <td>1</td>
    </tr>
    <tr>
      <th>1</th>
      <td>14.0</td>
      <td>1</td>
      <td>1</td>
    </tr>
    <tr>
      <th>2</th>
      <td>14.8</td>
      <td>1</td>
      <td>1</td>
    </tr>
    <tr>
      <th>3</th>
      <td>13.6</td>
      <td>1</td>
      <td>2</td>
    </tr>
    <tr>
      <th>4</th>
      <td>13.6</td>
      <td>1</td>
      <td>2</td>
    </tr>
  </tbody>
</table>
</div>",
  lang: "text",
)

#code(
  "formula = \"hs~C(fetus) + C(observer) + C(fetus):C(observer)\"
lm = smf.ols(formula, data).fit()
res = anova_lm(lm)

print(res)",
)

#code(
  "                        df      sum_sq     mean_sq            F        PR(>F)
C(fetus)               2.0  324.008889  162.004444  2113.101449  1.051039e-27
C(observer)            3.0    1.198611    0.399537     5.211353  6.497055e-03
C(fetus):C(observer)   6.0    0.562222    0.093704     1.222222  3.295509e-01
Residual              24.0    1.840000    0.076667          NaN           NaN",
  lang: "text",
)

=== 平方和

- 处理平方和 1

$ "SS"_A = s t sum_(i=1)^r (macron(X)_(i ⋅ ⋅) - X̂)^2 $

- 处理平方和 2

$ "SS"_B = r t sum_(j=1)^s (macron(X)_(⋅ j ⋅) - X̂)^2 $

- 交互平方和

$ "SS"_(A B) = t sum_(i=1)^r sum_(j=1)^s (macron(X)_(i j ⋅) - macron(X)_(i ⋅ ⋅) - macron(X)_(⋅ j ⋅) - X̂)^2 $

- 误差平方和

$ "SS"_E = sum_(i=1)^r sum_(j=1)^s sum_(k=1)^t (X_(i j k) - macron(X)_(i j ⋅))^2 $

- 期望

$ 𝔼[S_A] = (r - 1) σ^2 + s t sum_(i=1)^r α_i^2 $

$ 𝔼[S_B] = (s - 1) σ^2 + r t sum_(i=1)^r β_j^2 $

$ 𝔼[S_(A B)] = (r - 1)(s - 1) σ^2 + t sum_(i=1)^r sum_(j=1)^r γ_(i j)^2 $

$ 𝔼[S_E] = r s (t - 1) σ^2 $

== 嵌套双因素

设样本受因素$𝑨$影响，而因素$𝑨$又受因素$B$影响，两个因素分别有$p, q$个水平，每个因素$B$有$n$个观测值。

$ "SS"_T = "SS"_B + "SS"_E $

#figure(
  table(
    columns: 5,
    align: center + horizon,
    inset: 0.6em,
    stroke: table-three-line(rgb("000")),
    table.header([方差来源], [平方和], [自由度], [均方], [F 值]),

    [因素 A], [$"SS"_A$], [$p - 1$], [$"SS"_A / (p - 1)$], [$"MS"_A / "MS"_(B(A))$],
    [因素 B(A)], [$"SS"_(B(A))$], [$q - p$], [$"SS"_(B(A)) / (q - p)$], [$"MS"_(B(A)) / "MS"_E$],
    [误差], [$"SS"_E$], [$p q n - q$], [$"SS"_E / (p q n - 1)$], [],
    [总和], [$"SS"_T$], [$p q n - 1$], [], [],
  ),
  caption: [嵌套双因素方差分析表],
)

=== 平方和

- 处理平方和（因素 A 间）

$ "SS"_A = sum n_(i ⋅) (macron(X)_(i ⋅ ⋅) - X̂)^2 $

- 处理平方和 2（因素 A 内因素 B 间）

$ "SS"_(B(A)) = sum sum n_(i j) (macron(X)_(i j ⋅) - macron(X)_(i ⋅ ⋅))^2 $

- 误差平方和

$ "SS"_E = sum sum sum (macron(X)_(i j k) - macron(X)_(i j ⋅))^2 $
