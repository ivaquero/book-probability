#import "lib/lib.typ": *
#show: chapter-style.with(title: "极限定理", info: info)

在$n → ∞$的极限下，样本均值会稳定在均值附近，其分布则趋于正态。本章先用不等式给出概率界，再以两个大数定律与中心极限定理说明这两件事，最后由正态样本导出$χ^2$、$t$、$F$三种抽样分布。

= 不等式
<不等式>

== 联合期望约束
<联合期望约束>

Cauchy-Schwarz 不等式是数学史上最著名的不等式之一。在概率论中，其形式如下

#theorem(ctext("Cauchy-Schwarz 不等式"))[
  对于具有有限方差的任意随机变量$X$和$Y$
  $ |𝔼[X Y]| ≤ sqrt(𝔼[X^2] 𝔼[Y^2]) $
]

Cauchy-Schwarz 不等式给出了联合期望的边际上限，在证明中应用广泛。如对$X = X⋅1$，有$|𝔼[X]| ≤ sqrt(𝔼[X^2] 𝔼[1^2])$，化简得$(𝔼[X])^2 ≤ 𝔼[X^2]$。

== 凸性判定

Jensen 不等式刻画的是凸函数与期望的先后次序：若$f$为凸函数，则$f(𝔼[X]) ≤ 𝔼[f(X)]$。它的前提是已知$f$的凸性（convexity），并不是用来「判定数据集的凸性」，给出的结论是随机变量经凸变换后的期望界。在概率论中，其形式如下

#theorem(ctext("Jensen 不等式"))[
  设$X$是一个随机变量。若$g$是
  - 凸函数，则$𝔼[g(X)] ≥ g(𝔼[X])$
  - 凹函数，则$𝔼[g(X)] ≤ g(𝔼[X])$
  在这两种情况下，只有当存在常数$a$和$b$，使得$g(X) = a + b X$的概率为$1$时，等号才可能成立。
]

#corollary[
  - $𝔼[|X|] ≥ |𝔼[X]|$
  - $𝔼[1 / X] ≥ 1 / (𝔼[X]), quad ∀X > 0$
  - $𝔼[log(X)] ≤ log(𝔼[X]), quad ∀X > 0$
]

== 尾概率约束

#theorem(ctext("Markov 不等式"))[
  对任意随机变量$X$和常数$a > 0$，有
  $ P(|X| ≥ a) ≤ frac(𝔼[|X|], a) $
]

为了直观起见，令$X$成为从人口中随机抽取的个体的收入。取$a = 2𝔼[X]$，Markov 不等式表示为$P(X ≥ 2𝔼[X]) ≤ 1 / 2$，即不可能有一半以上的人的收入至少是平均收入的 2 倍。将 2 替换成其他正整数，不等式也成立。

Markov 不等式是一个粗略的约束，它完全不需要对$X$作任何假设。下面 2 个不等式几乎不需要额外的工作就可以从 Markov 不等式中推导出来，它们通常可以给出比前者更好的约束。

#theorem(ctext("Chebyshev 不等式"))[
  设随机变量$X$具有均值$μ$和方差$σ^2$，则对常数$a > 0$，有
  $ P(|X - μ| ≥ a) ≤ σ^2 / a^2 $
]

令$a = c σ$，得

$ P(|X - μ| ≥ c σ) ≤ 1 / c^2 $

这就给出了一个概率上限，即随机变量偏离均值超过$c$个标准差的概率。

#let cheby(const) = {
  calc.round(1 - 1 / calc.pow(const, 2), digits: 2)
}

#corollary[
  任意分布下，至少有 #cheby(2) 的数据落在距均值$2$个标准差以内，至少有 #cheby(3) 落在$3$个标准差以内，至少有 #cheby(6) 落在$6$个标准差以内。
]

#example[
  设随机变量$X$的均值为$μ$、方差为$4$，不假设其分布。估计$P(|X - μ| ≥ 6)$的上界，并与$X ∼ 𝒩(μ, 4)$时的精确值比较。

  *解*：此处$σ = 2$，$6 = 3σ$，由 Chebyshev 不等式$P(|X - μ| ≥ 6) ≤ 1 / 3^2 = 1 / 9 ≈ 0.111$；若$X$为正态，精确值约为$2 Φ(-3) ≈ 0.0027$，比界小约 40 倍——界松，但它对任意分布都成立。
]

#theorem(ctext("Chernoff 不等式"))[
  设随机变量$X$，对常数$a$与$t > 0$，有
  $
    P(X ≥ a) ≤ frac(𝔼[e^(t X)], e^(t a)), quad P(X ≤ -a) ≤ frac(𝔼[e^(-t X)], e^(t a))
  $

  两式相加得双侧界$P(|X| ≥ a) ≤ frac(𝔼[e^(t X)], e^(t a)) + frac(𝔼[e^(-t X)], e^(t a))$；若$X$关于$0$对称（如下文的$Z$），可简记为$2 𝔼[e^(t X)] / e^(t a)$。
]

Chernoff 不等式有两个非常好的特点：

- 右边可以对$t$进行优化，以给出最严格的上界
- 若$X$的 MGF 存在，则边际中的分子就是 MGF

设$Z ∼ 𝒩(0, 1)$。根据 68-95-99.7% 法则，可知$P(|Z| > 3) = 2⋅Φ(-3) ≈ 0.003$。

由 Markov 不等式

$ P(|Z| > 3) ≤ frac(𝔼[|Z|], 3) = 1 / 3⋅2⋅1 / sqrt(2pi) ≈ 0.27 $

由 Chebyshev 不等式

$ P(|Z| > 3) ≤ 1 / 9 ≈ 0.11 $

由 Chernoff 不等式

$
  P(|Z| > 3)
  = 2 P(Z > 3) ≤ 2e^(-3t) 𝔼[e^(t Z)]
  = 2e^(-3t)⋅e^(t^2 / 2) limits(≈)^(t=3) 0.022
$

= 大数定律
<大数定律>

大数定律（law of large numbers，LLN）指出，随着$n$的增长，样本均值$macron(X_n)$会趋近于真实均值$μ$。LLN 有两个版本，即"强"（SLLN）和 "弱"（WLLN），它们对随机变量序列收敛到一个数的含义所使用的定义略有不同。

#theorem(ctext("强大数定律"))[
  又称 Kolmogorov 大数定律，其表明，样本均值$macron(X_n)$逐步收敛至真实均值$μ$的概率为$1$。即设$X_i$独立同分布，且期望值$𝔼[X_i] = μ, quad ∀i ∈ ℕ$，则
  $ P{lim_(n → ∞)(1 / n sum X_i) = μ} = 1 $
]

#theorem(ctext("弱大数定律"))[
  又称辛钦（Khintchine，1929）大数定律，其表明，用算术均值来近似实际真值是合理的。即设$X_i$独立同分布，且期望值$𝔼[X_i] = μ, quad ∀i ∈ ℕ$，则$∀ϵ > 0$，有

  $ lim_(n → ∞) P{|(1 / n sum X_i) - μ| < ϵ} = 1 $
]

#figure(
  image("images/trials/trials-lln.png", width: 50%),
  caption: "大数定律",
)

读图提示：多条折线是独立重复实验的样本均值轨迹，水平虚线是真实均值$μ$；随$n$增大轨迹逐渐收束到$μ$附近，收敛速度由 CLT 描述（误差约$σ / sqrt(n)$）。

== 经验 CDF

令$X_1, …, X_n$独立同分布于 CDF 为$F$的随机分布。对于每个数$x$，令$R_n (x)$统计$X_1, …, X_n$中有多少个小于或等于$x$，即

$ R_n (x) = sum_(j=1)^n I (X_j ≤ x) $

由于示性函数$I(X_j ≤ x)$独立同分布于成功概率$F(x)$，可知$R_n (x)$是参数为$n$和$F(x)$的二项分布。由此，给出 经验 CDF 定义。

#definition[
  $X_1, …, X_n$的经验 CDF 为
  $ hat(F)_n (x) = frac(R_n (x), n) $
]

经验 CDF 常用于非参数统计中，它试图在不对随机样本的分布族做出强假设的情况下理解该样本。例如，与其假设$X_1, …, X_n ∼ 𝒩(μ, σ^2)$，非参数方法允许$X_1, …, X_n ∼ F$的任意 CDF $F$，然后使用经验 CDF 作为$F$的近似值。LLN 确保我们在收集越来越多的样本时，这个近似值在极限范围内是有效的：在每个$x$值上，经验 CDF 都会向真实 CDF 收敛。

= 中心极限定理
<中心极限定理>

中心极限定理（central limit theorem，CLT）指出，对于大$n$，标准化后$macron(X_n)$的分布接近标准正态分布$𝒩(0, 1)$。

#theorem[
  当$n → ∞$，有
  $ sqrt(n)(frac(macron(X_n) - μ, σ)) → 𝒩(0, 1) $
  从而有
  $ macron(X_n) ∼ 𝒩(μ, σ^2 / n) $
]

CLT 是一个渐近的结果，它告诉我们当$n → ∞$时的$macron(X_n)$的极限分布，也提出了当$n$较大但有限时的$macron(X_n)$分布的近似值。

#corollary[
  当$n → ∞$，
  - $Y ∼ "Bin"(n, p) → 𝒩(n p, n p(1 − p))$
  - $Y ∼ "Pois"(λ) → 𝒩(λ, λ)$
  - $Y ∼ "Gamma"(n, λ) → 𝒩(n / λ, n / λ^2)$
]

二项分布的正态近似是对 Poisson 近似的补充：Poisson 近似在$p$较小时最好，正态近似则在$n$较大、$p$接近$1 / 2$时最好——此时$Y$的分布本已接近对称（$p = 1 / 2$ 时严格对称），正态近似恰与之匹配。下面严格表述这一近似。

#theorem(ctext("De Moivre-Laplace 定理"))[
  设随机变量$X_1, X_2, …, X_n limits(∼)^("i.i.d.") "Bern"(p)$，记$S_n = sum_(i=1)^n X_i ∼ "Bin"(n, p)$，则对任意实数$x$，有

  $
    lim_(n → ∞) P{frac(S_n - n p, sqrt(n p (1 - p))) ≤ x} = ∫_(-∞)^x 1 / sqrt(2pi) e^(frac(-t^2, 2)) dd(t) = Φ(x)
  $
]

#example[
  掷 100 次均匀硬币，记正面数为$X ∼ "Bin"(100, 0.5)$，用 CLT 近似$P(45 ≤ X ≤ 55)$。

  *解*：$n p = 50$，$sqrt(n p(1 - p)) = 5$，不做修正时
  $ P(45 ≤ X ≤ 55) ≈ Φ(1) - Φ(-1) ≈ 0.683; $
  加上连续性修正（边界取 44.5 与 55.5）得$Φ(1.1) - Φ(-1.1) ≈ 0.729$，与精确值 0.729 接近。
]

CLT 可以用模拟直接观察：从均匀分布反复抽样取均值，均值分布随$n$增大迅速逼近钟形。

```python
rng = np.random.default_rng(42)
n = 100000
data = rng.random(n)
avg2 = data.reshape((n // 2, 2)).mean(axis=1)
avg10 = data.reshape((n // 10, 10)).mean(axis=1)
fig, axes = plt.subplots(1, 3, figsize=(8, 4), sharex=True)
for ax, d, title in zip(axes, [data, avg2, avg10], ["data", "avg of 2", "avg of 10"], strict=True):
    ax.hist(d, bins=50)
    ax.set(title=title)
```

#figure(
  image("images/trials/uniform-sample-mean.png", width: 60%),
  caption: "均匀样本均值的分布随样本量增大趋近正态",
)

== 三种收敛

三种收敛方式刻画随机变量序列走向极限的不同强度：几乎必然收敛最强，依概率收敛次之，依分布收敛最弱。LLN 给出样本均值的依概率（乃至几乎必然）收敛，CLT 给出标准化和的依分布收敛。下面对三种收敛分别给出严格定义。

#definition[
  设${X_n}$是随机变量序列，若$P(lim_(n → ∞) X_n = x_0) = 1$，即$X_n$逐步收敛至$x_0$的概率为$1$，则称$X_n$几乎必然收敛（almost sure convergence）于$x_0$，记为$X_n limits(→)^(a.s.) x_0$。

  SLLN 就是几乎必然收敛。
]

#definition[
  设${X_n}$是随机变量序列，若$∀ϵ > 0$，有
  $ lim_(n → ∞) P(|X_n - x_0| ≥ ϵ) = 0 $
  则称$X_n$依概率收敛（convergence in probability）于$x_0$，记为$X_n limits(→)^p x_0$。

  WLLN 就是依概率收敛。
]

#definition[
  设随机变量序列${X_n}$与随机变量$X_0$的 CDF 分别为$F_n (⋅)$和$F_0 (⋅)$，若在$F_0$的每个连续点处都有
  $ lim_(n → ∞) F_n(x) = F_0(x) $

  则称${X_n}$依分布收敛（convergence in distribution）于$X_0$，记为$X_n limits(→)^d X_0$，意味着$X_n$的 CDF 越来越接近$X_0$的 CDF（随机变量的 PDF 并不总存在）。

  CLT 就是依分布收敛。
]

#tip[
  CLT 要求均值与方差都有限，WLLN 的条件则更弱——辛钦那条只需期望有限，方差可以不存在。然而凡事总有例外，Cauchy 分布连均值都不存在，因此 WLLN 与 CLT 都不适用。无论$n$多大，$n$个 Cauchy 分布的样本均值仍是 Cauchy 分布。
]

= 抽样分布
<抽样分布>

检验与置信区间都需要从正态样本构造$χ^2$、$t$、$F$ 等抽样分布；下面先给出它们的定义，再说明彼此的关系。

== $χ^2$ 分布

#definition[
  设$V = Z_1^2 + … + Z_n^2$，其中，$Z_1, …, Z_n$独立同分布于$𝒩(0, 1)$，则$V$服从$n$自由度的卡方分布，记作$V ∼ χ_n^2$，对$x > 0$，其 PDF 为
  $ frac(1, Γ(n/2)⋅2^(n/2)) e^(-x/2)⋅x^((n/2 - 1)) $
  不难发现，$χ_n^2$分布是 Gamma 分布的一种特例，即$"Gamma"(n/2, 1/2)$。
]

#sgrid(
  figure(
    image("images/distrib/distrib-chi2-pdf.png", width: 90%),
    caption: "χ² 分布 PDF",
  ),
  figure(
    image("images/distrib/distrib-gamma-pdf.png", width: 90%),
    caption: "Gamma 分布 PDF",
  ),
  columns: (200pt,) * 2,
  gutter: 2pt,
  caption: "χ²分布与Gamma分布",
)

设$X_1, …, X_n$独立同分布于$𝒩(μ, σ^2)$，则其样本方差为

$ S_n^2 = frac(1, n-1) sum_(j=1)^n (X_j - macron(X_n))^2 $

从而有

$ frac((n-1) S_n^2, σ^2) ∼ χ^2_(n-1) $

== 学生$t$分布

学生$t$分布，简称$t$分布，是来自正态总体的样本均值的分布，通常用于总体均值与标准差均未知的小样本。$t$分布的实质是用样本标准差$S$代替未知的总体标准差$σ$：标准化量由$Z = (macron(X) - μ) / (σ / sqrt(n))$变为$t = (macron(X) - μ) / (S / sqrt(n))$，分母正是均值的标准误差$S / sqrt(n)$。

#definition[
  设$Z ∼ 𝒩(0, 1)$、$V ∼ χ^2_n$且$Z$与$V$独立，则
  $
    T = frac(Z, sqrt(V / n)) ∼ t_n
  $

  即$T$服从自由度为$n$的$t$分布，记作$T ∼ t_n$。统计中常用的是它的样本形式：对来自正态总体的$n$个观测，$Z = (macron(X) - μ) / (σ / sqrt(n)) ∼ 𝒩(0, 1)$与$V = (n - 1) S^2 / σ^2 ∼ χ^2_(n - 1)$相互独立，代入上式得
  $
    frac(macron(X) - μ, S / sqrt(n)) = frac(macron(X) - μ, "sem") ∼ t_(n - 1)
  $

  两个$n$相差$1$，是因为$S^2$只消耗$n - 1$个自由量，其中$"sem" = S / sqrt(n)$正是均值的标准误差。其 PDF 为

  $
    h(t) = frac(Γ((n + 1)/2), sqrt(pi n) Γ(n/2))(1 + t^2/n)^(-(n + 1)/2)
  $
]

#theorem[
  $t$分布的 PDF 与标准正态分布相似，只是尾部更重一些。其性质如下

  - 关于$x = 0$对称，即$T ∼ t_n$ ⇒ $-T ∼ t_n$
  - 收敛于标准正态分布
  - 离散程度与$n$呈负相关
  - $t_1$为 Cauchy 分布
]

#sgrid(
  figure(
    image("images/distrib/distrib-t-pdf.png", width: 90%),
    caption: "t 分布 PDF",
  ),
  figure(
    image("images/distrib/distrib-cauchy-pdf.png", width: 90%),
    caption: "Cauchy 分布 PDF",
  ),
  columns: (200pt,) * 2,
  gutter: 2pt,
  caption: "t分布与Cauchy分布",
)

== $F$ 分布

$F$分布用于比较两组正态分布数据的可变性，并确定方差分析的临界值，即，判断两个总体是否有相同的方差。

#definition[
  设$X_1 ∼ χ^2(n)$、$X_2 ∼ χ^2(m)$且二者独立，则
  $ frac(X_2/m, X_1/n) ∼ F(m, n) $
]

#figure(
  image("images/distrib/distrib-f-pdf.png", width: 40%),
  caption: "F 分布 PDF",
)

#theorem[
  - $F ∼ F(m, n)$ ⇒ $1 / F ∼ F(n, m)$
  - $t ∼ t(n)$ ⇒ $t^2 ∼ F(1, n)$
]

#theorem[
  当$X_i ∼ 𝒩(μ_1, σ_1^2)$，$Y_j ∼ 𝒩(μ_2, σ_2^2)$，且$X$和$Y$独立，$S_X^2$、$S_Y^2$为两组样本方差，则
  $
    frac(S_Y^2 / σ_2^2, S_X^2 / σ_1^2) ∼ F(m - 1, n - 1)
  $
]

#theorem[
  当$σ_1^2 = σ_2^2$，记合并样本方差 $S_p^2 = frac(1, n + m - 2)(sum_(i=1)^n (X_i - macron(X))^2 + sum_(j=1)^m (Y_j - macron(Y))^2)$，则

  $
    frac((macron(X) - macron(Y)) - (μ_1 - μ_2), sqrt(S_p^2 (1 / n + 1 / m))) ∼ t(n + m - 2)
  $
]

#figure(
  table(
    columns: 4,
    align: center + horizon,
    inset: 0.65em,
    stroke: table-three-line(rgb("000")),
    table.header([分布], [构成一], [构成二], [统计量]),
    [$χ^2$分布], [$X ∼ 𝒩(0, 1)$], [], [$sum X^2$],
    [$t$分布], [$X ∼ 𝒩(0, 1)$], [$Y ∼ χ^2(n)$], [$X / sqrt(Y/n)$],
    [$F$分布], [$X ∼ χ^2(n)$], [$Y ∼ χ^2(m)$], [$frac(Y/m, X/n)$],
  ),
  caption: "抽样分布",
)

= 习题

+ 掷$100$枚均匀硬币，用中心极限定理（含连续性修正）估计正面数至少为$60$的概率。
+ 设$X ∼ "Pois"(100)$，用正态近似估计$P(X ⩽ 110)$。
+ 分别说明弱大数定律与中心极限定理回答的问题。
+ 设$X_1, …, X_16 limits(∼)^("i.i.d.") 𝒩(μ, 4)$，写出$(macron(X) - μ) / (S / 4)$的分布，并求$P(|T| > 2.131)$。
