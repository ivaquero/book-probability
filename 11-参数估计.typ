#import "lib/lib.typ": *
#show: chapter-style.with(title: "参数估计", info: info)

本章先把概率章建立的期望与方差落到样本上，给出样本均值与样本方差的性质；然后给出点估计的两条主线——矩估计与最大似然估计，以及评判估计量优劣的无偏性与均方误差；随后转向区间估计，介绍枢轴变量法；最后把假设检验的基本概念、两类错误与检验力、效应量与样本量一并纳入，为后续各检验章节建立共同语言。

= 样本矩
<样本矩>

#definition[
  令$X_1, X_2, …, X_n$为独立同分布随机变量，则其$k$阶样本原点矩为
  $ M_k = frac(1, n) sum_(j=1)^n X_j^k $
]

#theorem[
  令$X_1, X_2, …, X_n$为独立同分布，且均值为$μ$、方差为$σ^2$的随机变量，则样本的
  - 期望为：$𝔼[macron(X_n)] = μ$
  - 方差为：$"Var"(macron(X_n)) = frac(σ^2, n)$
]

总体均值 $μ$ 常用样本均值 $macron(X_n) = frac(1, n) sum_(i=1)^n X_i$ 估计，由期望的线性性，其期望恰为 $μ$：

$ 𝔼[macron(X_n)] = frac(1, n) sum_(i=1)^n 𝔼[X_i] = μ $

但在估计方差时，若用 $macron(X_n)$ 代替总体均值 $μ$，并将各偏差平方除以 $n$，所得的「朴素」样本方差并不是 $σ^2$ 的无偏估计。先展开平方和，并利用 $sum_(i=1)^n X_i = n macron(X_n)$：

$
  sum_(i=1)^n (X_i - macron(X_n))^2
  & = sum_(i=1)^n X_i^2 - 2 macron(X_n) sum_(i=1)^n X_i + n macron(X_n)^2 \
  & = sum_(i=1)^n X_i^2 - n macron(X_n)^2
$

由 $"Var"(X) = 𝔼[X^2] - 𝔼[X]^2$，有 $𝔼[X_i^2] = σ^2 + μ^2$，且

$ 𝔼[macron(X_n)^2] = "Var"(macron(X_n)) + 𝔼[macron(X_n)]^2 = frac(σ^2, n) + μ^2 $

于是对朴素样本方差取期望：

$
  𝔼[frac(1, n) sum_(i=1)^n (X_i - macron(X_n))^2]
  & = frac(1, n) [n (σ^2 + μ^2) - n (frac(σ^2, n) + μ^2)] \
  & = frac(n - 1, n) σ^2
$

偏差恰为因子 $(n - 1) / n$。故 $σ^2$ 的无偏估计——样本方差——应除以 $n - 1$：

$ S_n^2 = frac(1, n - 1) sum_(i=1)^n (X_i - macron(X_n))^2 $

样本标准差$S_n = sqrt(S_n^2)$（样本方差的开方）估计的是总体标准差$σ$，刻画样本值自身的离散程度；它不是标准误差。均值的标准误差（standard error of the mean，SEM）定义为$sqrt("Var"(macron(X_n))) = σ / sqrt(n)$，实践中用$S_n / sqrt(n)$估计，两者相差一个$sqrt(n)$因子。

#figure(
  image("images/metric/metric-sem.png", width: 50%),
  caption: "样本的均值、方差和标准差",
)

#example[
  设$X_1, X_2$独立同分布、方差为$σ^2$，验证除以$n - 1$的样本方差$S_2^2$是$σ^2$的无偏估计。

  *解*：$macron(X_2) = (X_1 + X_2) / 2$，于是
  $
    S_2^2 = frac(1, 2 - 1) [(X_1 - macron(X_2))^2 + (X_2 - macron(X_2))^2] = frac((X_1 - X_2)^2, 2),
  $
  故$𝔼[S_2^2] = frac("Var"(X_1) + "Var"(X_2), 2) = σ^2$；若分母用$n = 2$，期望只有$σ^2 / 2$，系统性偏低。
]

= 点估计

== 矩估计

即经验分布函数的矩。

- 原点矩

$ a_k = 1 / n sum_(1)^n X_i^k $

- 中心矩

$ m_k = 1 / n sum (X_i - macron(X_n))^k $

#tip[
  $m_2 = (n - 1) / n S^2$
]

由随机样本计算出的分布参数估计总体分布参数（分布已知）

$ a_m = integral_(-∞)^∞ x^m f(x; θ_1, ⋯, θ_k) dd(x) $

== 最大似然估计

由样本分布估计总体分布

$ L(x_1, ⋯, x_n; θ_1, ⋯, θ_n) = op("argmax")_(θ_1, ⋯, θ_n) product f(x_i; θ_1, ⋯, θ_n) $

由

$ ln L = sum ln f(X_i; θ_1, …, θ_k) $

建立方程组

$ pdv(ln L, θ_i) = 0 $

得极值点

== 点估计评判

- 无偏性

$ E_(θ_1, ⋯, θ_n)[ĝ(x_i)] = g(θ_1, ⋯, θ_n) $

当$N → ∞$，

$ sum ĝ(x_i) / N → g(θ_1, ⋯, θ_n) $

- 最小均方误差

$ 𝔼_θ[(hat(θ) - θ)^2] = "Var"_θ(hat(θ)) + [𝔼_θ(hat(θ)) - θ]^2 $

= 区间估计

== 概念

对统计量$hat(θ)_1(x_1, ⋯, x_n) ⩽ hat(θ)(x_1, ⋯, x_n)$

要求

1. $P_θ(hat(θ)_1(x_1, ⋯, x_n) ⩽ θ ⩽ hat(θ)_2(x_1, ⋯, x_n))$ 尽可能大
2. $hat(θ)_2 - hat(θ)_1$ 尽可能小

由于$1^(∘), 2^(∘)$在一定成都上相互矛盾，Neymann 提出*定义*：给定一个很小的数$α > 0$，对$∀θ, P_θ = 1 - α$，即区间估计的置信系数为$1 - α$

== 枢轴变量法

设$X_i$为$𝒩(μ, σ^2)$的样本，$σ^2$已知，则

$ (macron(X_n) - μ) / (σ / sqrt(n)) ∼ 𝒩(0, 1) $

记$Φ(x)$为$𝒩(0, 1)$的分布函数，对$β ∈ (0, 1)$，若$Φ(μ_β) = 1 - β$，则称$μ_β$为$𝒩(0, 1)$的上$β$分位点。

由$Φ(-t) = 1 - Φ(t)$，

$ P(-μ_(α / 2) ⩽ X ⩽ u_(α / 2)) = Φ(u_(α / 2)) - Φ(-u_(α / 2)) $

即

$ [hat(θ)_1, hat(θ)_2] = [macron(X_n) - σ dot u_(α / 2) / sqrt(n), macron(X_n) + σ dot u_(α / 2) / sqrt(n)] $

= 假设检验

== 参数

假设检验可分为参数检验和非参数检验。

参数检验设数据可由一个或多个参数定义的分布很好地描述，在大多数情况下由高斯分布定义。对于给定的数据集，然后确定该分布的最优拟合参数及其置信区间并进行解释。但，这种方法仅在给定数据集实际上与所选分布很好地接近时才有效。若不是，参数检验的结果可能完全错误。在那种情况下，必须使用不太敏感的非参数检验。

== 零分布、p 值

零分布（null distribution）是两总体样本的均值的差值分布，设检验中首先认为样本均符合此分布，这样的设称为零假设（null hypothesis），记做 H₀，定义另一个与零假设完全相反的备择设（alternative hypothesis），记做 Hₐ。

- H₀ 的条件下，出现极端的样本的概率即为 p-value，当其小于一定水平，即 p-value ⩽ α，说明此前假设的"意外"确实有别于整体，则可拒绝零假设
- 等号总是出现在零假设中

#figure(
  table(
    columns: 3,
    align: center + horizon,
    inset: 0.6em,
    stroke: table-three-line(rgb("000")),
    table.header([样本], [双尾], [单尾]),

    [样本与总体], [$≠$], [$> 或 <$],
    [配对样本], [$≠$], [$> 或 <$],
    [独立双样本], [等方差、异方差], [等方差、异方差],
  ),
  caption: [假设检验的样本类型],
)

== 错误、检验力

- 错误 I：假阳性错误，即在 H₀ 为真时，接受 Hₐ，错误 I 概率 $α$又称为显著性水平
- 错误 II：假阴性错误，即在 Hₐ 为真时，接受 H₀，错误 II 概率为$β = P(Z ⩽ Z_0 + z_α)$
- 假设检验的前提：简单随机样本，且相互独立
- 正态总体的抽样量：< 30，抽样分布为 _t_ 分布，≥ 30 均值的抽样分布为高斯分布。

统计检验的检验力（power）的确定以及揭示给定幅度的影响所需的最小样本量的计算被称为检验力检验（power test），是对 H₀ 检验的灵敏度的度量。它涉及四个因素：

- $α$，类型 I 错误的概率；
- $β$，类型 II 错误的概率，$1 - β$即检验功效；
- $d$，效应量
- $n$，样本量

选择以上因素中的 3 个，则第 4 个也随即确定。

#tip[
  当$n$一定时，$α, β$此消彼长。
  功效与参数间差异（均值差）、$α$、$n$呈正相关。
]

$β$的分布由下式计算，

$ Z_β = sqrt(n) δ / σ - Z_α $

其中，δ 为容许误差，$Z_β$为规范分布的单侧临界值。

#figure(
  image("images/inference/typei-error-power.png", width: 75%),
  caption: [type-i-error.power-diagram],
)

#figure(
  table(
    columns: 3,
    align: center + horizon,
    inset: 0.6em,
    stroke: table-three-line(rgb("000")),
    table.header([名词], [意义], [表示]),

    [置信区间], [估计总体真实值的范围], [均值 ± 误差限],
    [误差限], [估计值的最大误差], [临界值 × 标准误差],
    [显著性水平], [正态总体尾部的总概率], [$α$],
    [置信度], [落在中间区域的概率], [$1 - α$],
    [临界值], [], [$z_(α / 2), t_(α / 2)$],
    [p-value], [拒绝原设的最小显著性水平], [检验统计量得出],
  ),
  caption: [检验相关名词],
)

#tip[
  当$α = 0.05$，$z_(α / 2) = 1.96$，此时置信区间为$macron(X_n) ± 1.96 dot σ / sqrt(n)$
]

= 效应量

效应量（effect size）是指由于因素引起的差别，是度量处理效应大小的指标。是所研究的效应相对于样本方差 $σ$ 的大小。与显著性检验不同，这些指标不受样本容量影响。它表示不同处理下的总体均值之间差异的大小，可在不同研究之间进行比较。均值差异、方差分析解释比例、回归分析解释比例需要用效应量描述。当样本容量大到显著时，有必要报告效应量大小。

== Cohen's _d_

Jacob Cohen（1932∼1998）定义了 _d_ 值和两个总体的并合标准偏差（pooled standard deviation，$S_p^2$）

$ d = (macron(X)_1 - macron(X)_2) / S_p $

由 _t_ 值定义，$d = t / sqrt(n)$，对$k$个不同总体的样本

$ S_p^2 = frac(sum_(i=1)^k (n_i - 1) S_i^2, sum_(i=1)^k (n_i - 1)) $

其中，$S_i^2$为每个样本的方差。

当$k = 2$时，$S_p^2$即为不同总体 _t_ 检验中的$S_w^2$，即有

$ d = D / σ $

2009 年，Shlomo S. Sawilowsky（1954∼）在 Cohen 的基础上，完善了对 _d_ 值效应的描述。

#figure(
  table(
    columns: 2,
    align: center + horizon,
    inset: 0.6em,
    stroke: table-three-line(rgb("000")),
    table.header([Effect size], [Cohen's d]),

    [small+], [$0.01$],
    [small], [$0.20$],
    [medium], [$0.50$],
    [large], [$0.80$],
    [large+], [$1.20$],
    [huge], [$2.00$],
  ),
  caption: [Cohen's d 的效应量分级],
)

== 比例

对于比例，效应量$d$为

$ d = 2 dot (arcsin sqrt("prop"_1) - arcsin sqrt("prop"_2)) $

#code(
  "α = 0.05
β = 0.2

effect_size = proportion_effectsize(prop1=0.8, prop2=0.4)
print(f\"effect size: {effect_size}\")

n_samples = tt_ind_solve_power(effect_size=effect_size, alpha=α, power=1 - β)
print(f\"samples number: {n_samples}\")",
)

#code("effect size: 0.8448590295836149
samples number: 22.99320484793052", lang: "text")

#code("effect_size = tt_ind_solve_power(alpha=α, power=1 - β, nobs1=25)
print(effect_size)")

#code("0.8087077779214854", lang: "text")

== 样本量

设从中抽取样本的总体的均值为$μ_0$且标准差为 σ，而实际总体的均值为$μ = μ_0 + D$且标准差相同，则最小样本数量

$ n = (z_(1 - α / 2) + z_(1 - β))^2 / d^2 $

其中，$z = (x - μ) / σ$为 _Z_ 统计量，$d$为效应量。

换句话说，若真实均值的值为$μ_0$，所有检验中的至少$1 - α ％$可正确检测到；若真实均值偏移了$D$或更多，则应检测到这个可能性至少为$1 - β ％$。

对不同总体

$ n_1 = n_2 = (z_(1 - α / 2) + z_(1 - β))^2 (σ_1^2 + σ_2^2) / D^2 $

#code(
  "def sampleSize_oneGroup(d, α, β, σ=1) -> np.float16:
    n = np.round((stats.norm.ppf(1 - α / 2) + stats.norm.ppf(1 - β)) ** 2 * σ**2 / d**2)
    print(f\"You need at least {int(n):d} subjects.\")
    return n


def sampleSize_twoGroups(d, α, β, σ1=1.0, σ2=1.0) -> np.float16:
    n = np.round(
        (stats.norm.ppf(1 - α / 2) + stats.norm.ppf(1 - β)) ** 2
        * (σ1**2 + σ2**2)
        / d**2
    )
    print(f\"You need at least {int(n):d} subjects.\")
    return n


α, β = 0.05, 0.2
sampleSize_oneGroup(0.5, α, β)
print(\"-\" * 30)
sampleSize_twoGroups(0.4, α, β, σ1=0.6, σ2=0.6)",
)

#code(
  "You need at least 31 subjects.
------------------------------
You need at least 35 subjects.




np.float64(35.0)",
  lang: "text",
)
