#import "lib/lib.typ": *
#show: chapter-style.with(title: "参数检验", info: info)

本章先处理正态性这一前提：经验分布函数、概率图与 Shapiro-Wilk、KS 系检验；随后按单样本、配对双样本、独立双样本的顺序给出 _Z_ 与 _t_ 检验；再讨论方差齐性检验；最后以单因素与双因素方差分析收尾。ANOVA 的方法选择流程见@anova-flow。

= 正态性检验

== 经验分布函数

设$X_1, …, X_n$为来自总体$X$的样本，令$R_n(x)$统计其中不大于$x$的观测个数，即$R_n(x) = sum_(i=1)^n I(X_i ≤ x)$。定义经验分布函数（empirical CDF）为

$ F_n(x) = R_n(x) / n, x ∈ ℝ $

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

#code(read("python/ex12_probplot.py"))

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

#code(read("python/ex12_norm_interval.py"))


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

$ Z = (macron(X_n) - μ) / (σ / sqrt(n)) $

#tip[
  分母为分布跨度，跨度越小则统计量越大，越有可能拒绝 H₀。
]

$μ$的$1 - α$置信区间

$ P{|z| < z_(α / 2)} ⇒ (macron(X) ± z_(α / 2) σ / sqrt(n)) $

- $σ^2$ 未知（_t_ 检验）

由 _Z_ 统计量、$χ^2$分布和 _t_ 分布定义

$
  ((macron(X) - μ) / (σ / sqrt(n))) / sqrt(((n - 1) S^2 / σ^2) / (n - 1)) ∼ 𝒩(0, 1) / sqrt(χ^2(n - 1) / (n - 1))
$

化简左边的式子，可得

$ (macron(X) - μ) / (S / sqrt(n)) ∼ t(n - 1) $

$μ$的$1 - α$置信区间

$ P{|t| < t_(α / 2, n - 1)} ⇒ (macron(X) ± t_(α / 2, n - 1) S / sqrt(n)) $

#tip[
  当$σ$未知，可用极差 × 0.25 近似
]

#example[
  某厂商宣称灯泡平均寿命为$μ_0 = 1000$小时。抽检$n = 25$只，测得$macron(X) = 950$小时、样本标准差$S = 100$小时。在$α = 0.05$下检验寿命是否低于宣称值。

  *解*：设$H_0: μ = 1000$，$H_1: μ < 1000$（单侧）。总体方差未知，用 _t_ 统计量
  $ t = (macron(X) - μ_0) / (S / sqrt(n)) = (950 - 1000) / (100 / 5) = -2.5. $
  自由度$n - 1 = 24$，单侧临界值$t_(0.05, 24) ≈ -1.711$。因$-2.5 < -1.711$落入拒绝域，拒绝$H_0$。

  *结论解读*：样本数据与「平均寿命 1000 小时」的宣称不相容，有证据表明真实平均寿命偏低；$p$ 值约为$0.01$，即若宣称属实，观察到这么低样本均值的概率仅约 1%。
]

== 配对双样本

在两组相互比较中，必须区分两个案例。将在不同时间从同一受试者记录的两个值相互比较。例如，学生进入小学和第一年后的身高，以检查他们是否已经成长（每个小学生身高相互独立）。由于我们只对第一次和第二次测量中每个受试者的差异感兴趣，因此该检验称为配对$t$检验，相当于均值差异的单样本$t$检验。

由上，设身高变化由同一因素引起，即认为身高差来自同一分布$𝒩(μ_D, σ_D)$，则

$ t = macron(D) / (S_d / sqrt(n)) $

其中，$macron(D)$为样本差均值，$S_d$为样本差的样本方差

#code(read("python/ex12_paired_plot.py"))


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

$
  (macron(X)_1 - macron(X)_2) / (S_w sqrt(1 / n_1 + 1 / n_2)) ∼ t(n_1 + n_2 - 2)
$

其中，$S_w = sqrt(((n_1 - 1) S_1^2 + (n_2 - 1) S_2^2) / (n_1 + n_2 - 2))$ 为合并标准差（pooled standard deviation）。

$μ_1 - μ_2$的$1 - α$置信区间

$
  (macron(X)_1 - macron(X)_2 ± t_(α / 2, n_1 + n_2 - 2) S_w sqrt(1 / n_1 + 1 / n_2))
$

#example[
  比较两种教学法的效果：甲组$n_1 = 10$人，平均成绩$macron(X)_1 = 78$、$S_1 = 8$；乙组$n_2 = 12$人，$macron(X)_2 = 70$、$S_2 = 7$。假定两总体正态且方差相等，在$α = 0.05$下检验两法是否等效。

  *解*：设$H_0: μ_1 = μ_2$。合并标准差
  $ S_w = sqrt((9 ⋅ 64 + 11 ⋅ 49) / (10 + 12 - 2)) = sqrt(1085 / 20) ≈ 7.37. $
  于是
  $ t = (78 - 70) / (7.37 sqrt(1 / 10 + 1 / 12)) = 8 / (7.37 ⋅ 0.428) ≈ 2.54. $
  自由度$n_1 + n_2 - 2 = 20$，双侧临界值$t_(0.025, 20) ≈ 2.086$。因$2.54 > 2.086$，拒绝$H_0$。

  *结论解读*：两组成绩差异显著（$p ≈ 0.02$），甲法平均分更高；若方差齐性假设不成立，应改用下方的 Welch _t_ 检验（$σ_1, σ_2$未知但不等一行）。
]

- $σ_1, σ_2$未知，但不等

$ t = (macron(X)_1 - macron(X)_2) / sqrt(S_1^2 / n_1 + S_2^2 / n_2) $

使用 Satterthwaite 近似，使用自由度为下式的 _t_ 分布

$
  d f = (S_1^2 / n_1 + S_2^2 / n_2)^2 / ((S_1^2 / n_1)^2 / (n_1 - 1) + (S_2^2 / n_2)^2 / (n_2 - 1))
$

= 方差齐性检验

用于检验两组或多组样本的方差是否相等，是独立双样本 $t$ 检验选择等方差/异方差版本的前提。

== 单样本

$χ^2$检验用途非常广，它在分类资料统计推断中的应用，包括：两个率或两个构成比比较的检验；多个构成比比较的检验以及分类资料的相关分析等。

#tip[
  在大数据运营场景中，通常用在某个变量（或特征）值是否和因变量有显著关系。
]

由定义

$ χ^2 = (n - 1) S^2 / σ^2 = sum (X_i - macron(X))^2 / σ^2 ∼ χ^2(n - 1) $

$σ^2$的$1 - α$置信区间

$
  P{χ^2_(1 - α / 2, n - 1) < χ^2 < χ^2_(α / 2, n - 1)} ⇒ ((n - 1) S^2 / χ^2_(α / 2, n - 1), (n - 1) S^2 / χ^2_(1 - α / 2, n - 1))
$

== 双样本

H₀: 样本间是相互独立的。

构造 _F_ 统计量

$ (S_1^2 / S_2^2) / (σ_1^2 / σ_2^2) ∼ "F"(n_1 - 1, n_2 - 1) $

$σ_1^2 / σ_2^2$的$1 - α$置信区间

$
  P{F_(1 - α / 2)(n_1 - 1, n_2 - 1) < (S_1^2 / S_2^2) / (σ_1^2 / σ_2^2) < F_(α / 2)(n_1 - 1, n_2 - 1)} ⇒ ((S_1^2 / S_2^2) / F_(α / 2)(n_1 - 1, n_2 - 1), (S_1^2 / S_2^2) / F_(1 - α / 2)(n_1 - 1, n_2 - 1))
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
  caption: [ANOVA 方法选择流程],
) <anova-flow>

设样本有$k$个分组，受到同一因素 _A_ 影响，因素 _A_ 有$n_j$个水平，样本个数$n = k dot n_j$，可得样本方差（也叫均方）

$
  "MS"_T = frac("SS"_T, d f_T) = frac(1, d f_T) sum_(i, j) (X_(i j) - macron(X))^2
$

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

    [因素 A（组间）],
    [$"SS"_A$],
    [$k - 1$],
    [$"SS"_A / (k - 1)$],
    [$"MS"_A / "MS"_E$],

    [误差（组内）], [$"SS"_E$], [$n - k$], [$"SS"_E / (n - k)$], [],
    [总和], [$"SS"_T$], [$n - 1$], [], [],
  ),
  caption: [单因素方差分析表],
)

#tip[
  $F$值即为组间方差与组内方差的比值。组间的差异越大，$F$值越大，越可能拒绝 H₀。
]

#example[
  下面的数据包含$k = 3$个处理组、共$n = 22$个观测。经计算得组间平方和$"SS"_A = 15515.77$、组内平方和$"SS"_E = 39716.10$。在$α = 0.05$下检验三组均值是否相同。

  *解*：设$H_0: μ_1 = μ_2 = μ_3$。自由度$d f_A = k - 1 = 2$、$d f_E = n - k = 19$，于是
  $ "MS"_A = 15515.77 / 2 = 7757.88, quad "MS"_E = 39716.10 / 19 = 2090.32, $
  $ F = "MS"_A / "MS"_E = 7757.88 / 2090.32 = 3.71. $
  查表$F_(0.05)(2, 19) ≈ 3.52$。因$3.71 > 3.52$，拒绝$H_0$。

  *结论解读*：三组均值并非完全相同（$p ≈ 0.044 < 0.05$）；但 ANOVA 只告诉我们「至少有两组不同」，究竟哪两组有差异，需进一步做事后多重比较（见下文 Tukey 等方法）。下方代码给出同一数据的软件输出，数值与手算一致。
]

数据文件`data/altman_910.txt`记录两列：观测值`value`与处理组编号`treatment`。三个处理组共$22$个观测，前几个观测值为$243, 251, 275, 291, 347$，均属于第$1$组。

```python
import pandas as pd
import statsmodels.formula.api as smf
from statsmodels.stats.anova import anova_lm

data = pd.read_csv("data/altman_910.txt", sep=",", names=["value", "treatment"])
model = smf.ols("value~C(treatment)", data).fit()
res = anova_lm(model)

print(res)
```

软件输出的方差分析表整理如下，与手算结果一致。

#figure(
  table(
    columns: 5,
    align: center + horizon,
    inset: 0.6em,
    stroke: table-three-line(rgb("000")),
    table.header([方差来源], [自由度], [平方和], [均方], [$p$ 值]),

    [处理组], [$2$], [$15515.77$], [$7757.88$], [$0.0436$],
    [误差], [$19$], [$39716.10$], [$2090.32$], [—],
  ),
  caption: [单因素方差分析的软件输出],
)

#code(read("python/ex12_anova_ss.py"))


#figure(
  image("images/inference/anova-sum-squares.png", width: 75%),
  caption: [anova-sum-squares.diagram],
)

#tip[
  注意区别，样本与因素，双样本 ANOVA：$t_"val"^2 = F_"val"$
]

Galton 数据集按家庭记录了父亲、母亲身高（英寸）以及子女身高、性别与子女数。此处取父亲与母亲两列作两独立样本比较，例如第一个家庭的父亲身高$78.5$英寸、母亲身高$67.0$英寸，共有$4$个子女。

```python
import pandas as pd
import numpy as np
from scipy import stats

galton = pd.read_csv("data/galton.csv")
f_val, p_val = stats.f_oneway(galton["father"], galton["mother"])
t_val, p_val_t = stats.ttest_ind(galton["father"], galton["mother"])

print(f"from the t-test, t² = {t_val**2:5.3f}\nfrom the F-test, F = {f_val:5.3f}")

np.testing.assert_almost_equal(t_val**2, f_val)
```

```text
from the t-test, t² = 2083.481
from the F-test, F = 2083.481
```

=== 平方和

- 处理平方和（处理值对总均值的偏差平方和）

$
  "SS"_A = sum_(j=1)^k sum_(i=1)^(n_j) (macron(X)_(⋅ j) - macron(X))^2 = sum_(j=1)^k n_j (macron(X)_(⋅ j) - macron(X))^2
$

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
    [交互作用],
    [$"SS"_(A B)$],
    [$(r - 1)(s - 1)$],
    [$"SS"_(A B) / ((r - 1)(s - 1))$],
    [],

    [误差], [$"SS"_E$], [$r s (t - 1)$], [$"SS"_E / (r s (t - 1))$], [],
    [总和], [$"SS"_T$], [$r s t - 1$], [], [],
  ),
  caption: [等重复双因素方差分析表],
)

数据文件`data/altman_126.txt`含三列：`hs`为某测量值，`fetus`为胎龄组（$3$个水平），`observer`为观察者（$4$个水平）。每个组合重复测量$3$次，共$36$个观测；例如胎龄组$1$、观察者$1$的前三次测量为$14.3, 14.0, 14.8$。

```python
import pandas as pd
import statsmodels.formula.api as smf
from statsmodels.stats.anova import anova_lm

data = pd.read_csv("data/altman_126.txt", sep=",", names=["hs", "fetus", "observer"])
formula = "hs~C(fetus) + C(observer) + C(fetus):C(observer)"
lm = smf.ols(formula, data).fit()
res = anova_lm(lm)

print(res)
```

软件输出的方差分析表整理如下。

#figure(
  table(
    columns: 6,
    align: center + horizon,
    inset: 0.6em,
    stroke: table-three-line(rgb("000")),
    table.header([方差来源], [自由度], [平方和], [均方], [$F$ 值], [$p$ 值]),

    [胎龄组], [$2$], [$324.009$], [$162.004$], [$2113.10$], [$< 0.001$],
    [观察者], [$3$], [$1.199$], [$0.400$], [$5.21$], [$0.0065$],
    [交互作用], [$6$], [$0.562$], [$0.094$], [$1.22$], [$0.330$],
    [误差], [$24$], [$1.840$], [$0.077$], [—], [—],
  ),
  caption: [等重复双因素方差分析的软件输出],
)

胎龄组与观察者的主效应均显著，而交互作用不显著（$p = 0.330$），说明两因素的影响可近似视为可加。

=== 平方和

- 处理平方和 1

$ "SS"_A = s t sum_(i=1)^r (macron(X)_(i ⋅ ⋅) - macron(X))^2 $

- 处理平方和 2

$ "SS"_B = r t sum_(j=1)^s (macron(X)_(⋅ j ⋅) - macron(X))^2 $

- 交互平方和

$
  "SS"_(A B) = t sum_(i=1)^r sum_(j=1)^s (macron(X)_(i j ⋅) - macron(X)_(i ⋅ ⋅) - macron(X)_(⋅ j ⋅) + macron(X))^2
$

- 误差平方和

$
  "SS"_E = sum_(i=1)^r sum_(j=1)^s sum_(k=1)^t (X_(i j k) - macron(X)_(i j ⋅))^2
$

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

    [因素 A],
    [$"SS"_A$],
    [$p - 1$],
    [$"SS"_A / (p - 1)$],
    [$"MS"_A / "MS"_(B(A))$],

    [因素 B(A)],
    [$"SS"_(B(A))$],
    [$q - p$],
    [$"SS"_(B(A)) / (q - p)$],
    [$"MS"_(B(A)) / "MS"_E$],

    [误差], [$"SS"_E$], [$p q n - q$], [$"SS"_E / (p q n - q)$], [],
    [总和], [$"SS"_T$], [$p q n - 1$], [], [],
  ),
  caption: [嵌套双因素方差分析表],
)

=== 平方和

- 处理平方和（因素 A 间）

$ "SS"_A = sum n_(i ⋅) (macron(X)_(i ⋅ ⋅) - macron(X))^2 $

- 处理平方和 2（因素 A 内因素 B 间）

$ "SS"_(B(A)) = sum sum n_(i j) (macron(X)_(i j ⋅) - macron(X)_(i ⋅ ⋅))^2 $

- 误差平方和

$ "SS"_E = sum sum sum (macron(X)_(i j k) - macron(X)_(i j ⋅))^2 $

= 本章速览

正态性检验先确认参数方法的前提：小样本用 Shapiro-Wilk，大样本可辅以 QQ 图与 KS、AD 系检验。均值比较按设计分为单样本、配对与独立双样本，方差未知时统一落在$t$统计量与$t$分布上；方差齐性决定独立双样本使用合并方差还是 Welch 近似。ANOVA 把总平方和分解为组间与组内两部分，用$F$比值回答「至少两组不同」，事后多重比较才定位差异来源。

= 习题

+ 单样本$t$检验：$n = 16$、$macron(X) = 52$、$S = 8$、$μ_0 = 50$，在$α = 0.05$下检验均值是否为$50$。
+ 配对$t$检验：$10$对观测差值的均值为$2$、标准差为$4$，求$t$统计量。
+ 方差齐性检验：$S_1^2 = 9$（$n_1 = 10$）、$S_2^2 = 4$（$n_2 = 12$），求$F$统计量及其自由度。
+ 单因素 ANOVA：$k = 3$、$n = 30$、$"SS"_A = 60$、$"SS"_E = 120$，求$F$并判断三组均值是否相同（$α = 0.05$）。
