#import "lib/lib.typ": *
#show: chapter-style.with(title: "离散随机分布", info: info)

随机变量把试验结果翻译成数；刻画离散随机变量最基本的数据结构是它的分布。本章从概率质量函数出发，依次给出几种最常见的离散分布。

= 随机变量

#definition[
  给定一个具有样本空间$S$的实验，随机变量（_r.v._）是一个从样本空间$S$到实数$ℝ$的函数。
]

#tip[
  随机变量是对概率的一种简化表达。其保证了概率可以被轻松地函数化。
]

#definition[
  若存在1个有限值向量组$a_1, a_2, …, a_n$或1个无限值向量组$a_1, a_2, …,$，使得
  $ P(X = a_j "for some" j) = 1 $
  则称随机变量$X$是离散的。
]

= 概率函数

== 概率质量函数

#definition[
  离散随机变量$X$的概率质量函数（PMF）是由$p_X (x) = P(X=x)$给出的函数$p_X$。
  记支撑集$cal(S) = \{x : p_X (x) > 0\}$：$p_X$在$cal(S)$内取正值，在$cal(S)$外为$0$。
]

#theorem(ctext("有效 PMFs"))[
  设离散随机变量$X$的支撑集为$x_1, x_2, …$，$X$的 PMF $p_X$必须满足以下两个条件：

  + 非负的：$p_X (x) ≥ 0 quad "for all" x$，且当$x$属于$X$的支撑集时$p_X (x) > 0$，否则$p_X (x) = 0$
  + 和为$1$：$sum_(j=1)^(∞) p_X (x_j) = 1$
]

== 累积分布函数

#definition[
  随机变量$X$的累积分布函数（CDF）是由$F_X (x) = P (X≤x)$给定的函数。显然，CDF 是 PMF 的加和。
]

离散随机变量的 CDF 是分段常值的阶梯函数，由跳跃和平坦区域组成，不容易可视化，所以通常情况下只用 PMF 描述。

= 常见离散分布

== 离散均匀分布
<离散均匀分布>

#definition[
  均匀分布还有离散型：令$C$是一个有限的非空数集，从这些数中均匀随机地选择一个，记作$X ∼ "dUnif"(C)$。其 PMF 为

  $ P(X=x) = cases(frac(1, |C|) quad & x ∈ C, 0 quad & x ∉ C) $
]

== Bernoulli 分布

#definition[
  一项独立实验，其结果可能是"成功"或"失败"，但不可能两者兼有，这种实验被称为 Bernoulli 试验。 Bernoulli 随机变量可以看作是 Bernoulli 试验中成功的指标：若试验成功，它等于 1；若失败，它等于 0。
]

#definition[
  Bernoulli 试验产生的分布称 Bernoulli 分布，其是一种离散随机分布，其参数$p$满足

  - $P(X=1) = p$
  - $P(X=0) = 1−p$

  记作$X ∼ "Bern"(p)$
]

#theorem[
  Bernoulli 分布的 PMF 为

  $ p^k (1-p)^(1-k) quad "for" k ∈ {0,1} $

  或令$q = 1-p$

  $ p^k q^(1-k) quad "for" k ∈ {0,1} $
]

事件$A$的示性函数记作$I_A$或$I(A)$：$A$发生时取$1$，否则取$0$；当$p = P(A)$时$I_A ∼ "Bern"(p)$。性质与$P(A) = 𝔼[I_A]$将在【示性函数】中给出。

== 二项分布
<二项分布>

将相互独立的 Bernoulli 试验重复$n$次，所得成功次数的分布称二项分布（binomial distribution），其得名于二项式系数，记作$X ∼ "Bin"(n, p)$。

#theorem[
  二项分布的 PMF 为

  $ P(X = k) = binom(n, k) p^k (1 - p)^(n - k), k = 0, …, n $

  或令$q = 1-p$

  $ P(X = k) = binom(n, k) p^k q^(n - k), k = 0, …, n $
]

#theorem[
  设$X ∼ "Bin"(n, p)$且$q = 1 - p$，则$n - X ∼ "Bin"(n, q)$。
]

除了套用 PMF 公式，二项分布的概率与尾部概率可直接计算。例如掷一枚均匀骰子 $256$ 次，出现 $64$ 次「6」的单尾与双尾 $p$ 值：


```python
from scipy import stats
n, p, k = 256, 1 / 6, 64
one = stats.binomtest(k, n, p, alternative="greater").pvalue
two = stats.binomtest(k, n, p).pvalue
print(f"P(X>={k})={one:.3f}, two-sided={two:.3f}")
```


```text
P(X>=64)=0.000, two-sided=0.001
```

== Poisson 分布
<泊松分布>

Poisson 分布用于描述固定时间/空间内随机事件发生的次数。记作$X ∼ "Pois"(λ)$，其中，$λ$为事件发生的平均次数。

#definition[
  Poisson 分布的 PMF 为
  $ P(X = k) = frac(λ^k, k!) e^(-λ), k ∈ ℕ $
]

由二项分布，令$p = frac(λ, n)$，则有

$
  P(X = k) &= lim_(n → ∞) binom(n, k)(frac(λ, n))^k (1 - frac(λ, n))^(n - k)\
  &= lim_(n → ∞) frac(n!, (n-k)!) frac(1, k!)( frac(λ, n) )^k underbrace((1 - frac(λ, n))^(n), e^(-λ)) underbrace((1 - frac(λ, n))^(-k), 1)\
  &= lim_(n → ∞) frac(n!, (n-k)!) frac(1, n^k) frac(λ^k, k!) e^(-λ)
$

#tip[
  Poisson 分布的 PMF 中，归一化因子来自级数$sum_(k=0)^(∞) frac(λ^k, k!) = e^(λ)$；注意单项极限$lim_(k → ∞) λ^k / k! = 0$，给出$e^(λ)$的是求和而不是极限。
]

#figure(
  image("images/distrib/distrib-poisson-pmf.png", width: 40%),
  caption: "Poisson 分布",
)

#theorem[
  若随机变量$X$和$Y$相互独立，且$X ∼ "Pois"(λ_1)$，$Y ∼ "Pois"(λ_2)$，则

  - $X + Y ∼ "Pois"(λ_1 + λ_2)$
  - $X | (X + Y) ∼ "Bin"(X + Y, frac(λ_1, λ_1 + λ_2))$
]

#theorem[
  当$n → ∞, p → 0$，由于$λ = n p$为定值，此时二项分布的 PMF 收敛于 Poisson 分布，即
  $ "Bin"(n, p) → "Pois"(λ) $
]

#example[
  $n = 200$ 次独立试验，每次成功概率$p = 0.01$，求恰有 3 次成功的概率。

  *解*：精确值为二项分布
  $ P(X = 3) = binom(200, 3)(0.01)^3(0.99)^(197) ≈ 0.181. $
  用$λ = n p = 2$的 Poisson 分布近似：
  $ e^(-2) frac(2^3, 3!) = frac(8, 6) e^(-2) ≈ 0.180, $
  误差不到$1%$。
]

实际上，Poisson 分布与二项分布之间的逼近关系有以下经验准则

- $n ≥ 20, p ⩽ 0.05$ ⇒ $"Bin"(n, p) → "Pois"(λ)$
- $λ ≥ 20$ ⇒ $"Pois"(λ) → 𝒩(λ, λ)$（均值和方差均为$λ$、标准差为$√λ$的正态分布）

== 超几何分布
<超几何分布>

一个容器里$N$个球，其中$M$个白球、$N - M$个黑球。随机抽取$n$个，含$k$个白球的概率服从超几何分布，记作$X ∼ "HGeom"(N, M, n)$，相当于不放回抽样的二项分布。

#theorem[
  超几何分布的 PMF 为

  $ P(X=k) = frac(binom(M, k)binom(N - M, n-k), binom(N, n)) $
]

取$M$为关注的类别（白球或次品）、$N - M$为其余类别，即得常见的「次品数」提法：一批产品共$N$个，其中次品$M$个、合格品$N - M$个，抽取$n$个中的次品数$k$服从$"HGeom"(N, M, n)$。

#sgrid(
  figure(
    image("images/distrib/distrib-bin-pmf.png", width: 90%),
    caption: "二项分布",
  ),
  figure(
    image("images/distrib/distrib-hgeom-pmf.png", width: 90%),
    caption: "超几何分布",
  ),
  columns: (200pt,) * 2,
  gutter: 2pt,
  caption: "二项分布与超几何分布",
)

读图提示：两图横轴同为成功次数、纵轴为概率；二项（独立重复）与超几何（不放回）形状相近，差别在尾部——不放回的负相关使极端计数更少见。

不难知道，二项分布实验是独立重复的，而超几何分布实验是非独立重复的。

#example[
  12 件产品中有 4 件次品，不放回抽取 3 件，求恰有 1 件次品的概率；与二项分布近似比较。

  *解*：由超几何分布，
  $
    P(X = 1) = frac(binom(4, 1)binom(8, 2), binom(12, 3)) = frac(4 × 28, 220) ≈ 0.509.
  $
  若误用二项分布（每次仍以$4 / 12 = 1 / 3$的概率抽到次品）：
  $ binom(3, 1) (1 / 3) (2 / 3)^2 = frac(4, 9) ≈ 0.444, $
  偏低约 0.065——不放回抽样使各次结果负相关，样本量不小时不可用二项分布替代。
]

== 几何分布

#definition[
  反复做 Bernoulli 试验直到首次成功，把此前的失败次数记作$X$，则$X$服从几何分布，记作$X ∼ "Geom"(p)$；其得名于几何级数

  $
    G = sum_(i=0)^n r^(i) = frac(1 - r^(n+1), 1 - r), quad r ≠ 1
  $
]

#theorem[
  几何分布的 PMF 为

  $ P(X = k) = p(1-p)^k, k ∈ ℕ $

  或令$q = 1-p$

  $ P(X = k) = p q^k, k ∈ ℕ $
]

#sgrid(
  figure(
    image("images/distrib/distrib-bern-pmf.png", width: 90%),
    caption: "Bernoulli 分布",
  ),
  figure(
    image("images/distrib/distrib-geom-pmf.png", width: 90%),
    caption: "几何分布",
  ),
  columns: (200pt,) * 2,
  gutter: 2pt,
  caption: "Bernoulli分布与几何分布",
)

#example[
  某次试验成功概率$p = 1 / 6$，求首次成功前恰好失败 3 次的概率，以及失败至少 3 次的概率。

  *解*：由几何分布 PMF，$P(X = 3) = frac(1, 6)(frac(5, 6))^3 ≈ 0.0965$。失败至少 3 次即$X ≥ 3$，于是
  $
    P(X ≥ 3) = sum_(k = 3)^∞ frac(1, 6)(frac(5, 6))^k = (frac(5, 6))^3 ≈ 0.579.
  $
]

== 负二项分布
<负二项分布>

#definition[
  把几何试验一直做到第$r$次成功为止，此前的失败总数服从负二项分布：合格率为$p$时，它给出「恰好失败$k$次后才迎来第$r$次成功」的概率。记作$X ∼ "NBin"(r, p)$（$r = 1$时退化为几何分布），其得名于负二项式系数

  $ (1 - x)^(-r) = sum_(i=0)^(∞) binom(r + i - 1, i) x^i $
]

#theorem[
  负二项分布的 PMF 为

  $
    P(X = k) = binom(k + r - 1, r - 1) p^(r)(1 - p)^(k)
  $
]

== 负超几何分布

一批产品共$N$个，其中次品$M$个、合格品$N - M$个。不放回地逐个抽取，直到抽满$r$个次品为止，此时已抽到的合格品数$X$服从负超几何分布，取值$k = 0, …, N - M$。

负二项分布是几何分布的「有放回」重复版本，负超几何分布则是「不放回」版本，记作$X ∼ "NHGeom"(N, M, r)$。

#theorem[
  负超几何分布的 PMF 为

  $
    P(X = k) = binom(k + r - 1, k) frac(binom(N - r - k, M - r), binom(N, M))
  $
]

#sgrid(
  figure(
    image("images/distrib/distrib-nbinom-pmf.png", width: 90%),
    caption: "负二项分布",
  ),
  figure(
    image("images/distrib/distrib-nhgeom-pmf.png", width: 90%),
    caption: "负超几何分布",
  ),
  columns: (200pt,) * 2,
  gutter: 2pt,
  caption: "负二项分布与负超几何分布",
)

#example[
  合格率$p = 1 / 2$，求第 3 个合格品恰在第 5 次抽取时出现（即此前恰有 2 次失败）的概率。

  *解*：$r = 3$、$k = 2$，由负二项分布 PMF
  $
    P(X = 2) = binom(2 + 3 - 1, 3 - 1)(frac(1, 2))^3 (frac(1, 2))^2 = frac(6, 32) ≈ 0.1875.
  $
]

= 随机变量的函数

#definition[
  对样本空间 S、随机变量$X$和函数$g: ℝ → ℝ$，$g(X)$是将所有$s ∈ S$的$s$映射到$g(X(s))$的随机变量。
]

#definition[
  给定一个具有样本空间$S$的实验，若$X$和$Y$分别是将$s ∈ S$映射到$X(s)$和$Y(s)$的随机变量，则$g(X, Y)$就是将$s$映射到$g(X(s), Y (s))$的随机变量。
]

== 独立性

独立与条件独立的定义将在【独立与条件独立】中给出。

== 同分布

#definition[
  独立的随机变量若具有同一种分布，则称其独立同分布，记作$"i.i.d."$。
]

#theorem[
  若$X_1, …, X_n$独立同分布于$"Bern"(p)$，则$sum_(i=1)^n X_i ∼ "Bin"(n, p)$；反之，任何服从$"Bin"(n, p)$的随机变量都可表为$n$个独立$"Bern"(p)$指标之和。
]

#theorem[
  设$X$与$Y$相互独立、同属二项分布族，即$X ∼ "Bin"(n, p)$、$Y ∼ "Bin"(m, p)$（$n ≠ m$时二者并不真同分布，共用的只是成功概率$p$），则
  $
    (X + Y) ∼ "Bin"(n+m, p)\
    (X|X + Y = r) ∼ "HGeom"(n + m, n, r)
  $
]

= 小结

#let data = csv("data/dstr-discrete.csv")
#figure(
  tableq(data, 5, inset: 0.33em),
  caption: "主要离散分布关系",
)

由此可得两条常用近似：

+ $n p ≥ 5$ ⇒ $("Bin")(n, p) → 𝒩(n p, n p(1 - p))$
+ $N → ∞$ ⇒ $("HGeom")(N, M, n) → "Bin"(n, p)$（当$n$固定，则$p=M / N$固定）

= 习题

+ 设$X ∼ "Bin"(10, 0.3)$，求$P(X = 3)$、$𝔼[X]$与$"Var"(X)$。
+ 某呼叫中心每小时来电数服从$"Pois"(4)$，求下一小时恰有$2$通与至少有$1$通来电的概率。
+ 某抽奖中奖概率为$0.2$，反复独立抽奖，求$3$次之内至少中奖一次的概率。
+ 一批$20$件产品中有$5$件次品，随机抽取$4$件，求恰有$1$件次品的概率。
