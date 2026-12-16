#import "lib/lib.typ": *
#show: appendix-style.with(title: "概率统计", info: info)

= 统计测度
<统计测度>

== 期望与方差
<期望与方差>

#figure(
  table(
    columns: 3,
    align: center + horizon,
    inset: 0.6em,
    stroke: table-three-line(rgb("000")),
    table.header([分布], [$𝔼[X]$], [$"Var"(X)$]),

    [$"Bern"(p)$], [$p$], [$p(1 - p)$],
    [$"Bin"(n, p)$], [$n p$], [$n p(1 - p)$],
    [$"Pois"(λ)$], [$λ$], [$λ$],
    [$"Expo"(λ)$], [$1 / λ$], [$1 / λ^2$],
    [$𝒩(μ, σ^2)$], [$μ$], [$σ^2$],
    [$𝒩(0, 1)$], [$0$], [$1$],
    [$"Beta"(a, b)$], [$frac(a, a + b)$], [$frac(a b, (a + b)^2 (a + b + 1))$],
    [$"Gamma"(a, λ)$], [$a / λ$], [$a / λ^2$],
    [$chi^2_n$], [$n$], [$2 n$],
    [$"Unif"(a, b)$], [$frac(a + b, 2)$], [$(b - a)^2 / 12$],
    [$ln(a, b)$],
    [$frac(b - a, ln b - ln a)$],
    [$frac(b^2 - a^2, 2 ln frac(b, a)) - (frac(b - a, ln frac(b, a)))^2$],
  ),
  caption: "期望与方差",
)

== 特征函数
<特征函数>

$
  ϕ_X (t) & = 𝔼[e^(i t X)] = sum_(k=0)^∞ 𝔼[frac((i t)^k X^k, k!)] \
  & = 1 + frac(i t 𝔼[X], 1!) - frac(t^2 𝔼[X^2], 2!) + ⋯ quad "（各阶矩存在时）"
$

由上式，特征函数在$0$处的各阶导数给出全部矩。反过来，分布与特征函数一一对应（Lévy 唯一性定理），故只要两个随机变量的特征函数在$0$的某个邻域内相等，其分布必相同；而仅凭「各阶矩相同」判定分布相同还需矩问题可解这一附加条件，否则存在共享全部矩却并不相同的分布。

= 术语与记号
<术语与记号>

== 主用术语对照

#figure(
  table(
    columns: (1fr, 1.2fr, 2.2fr),
    align: (left + horizon, left + horizon, left + horizon),
    inset: 0.45em,
    stroke: table-three-line(rgb("000")),
    table.header([*主名*], [*英文 / 别名*], [*约定*]),
    [中位数], [median], [不用「中值」「中数」],
    [示性函数],
    [indicator function],
    [记作$I_A$或$I(A)$，不用「指示性随机变量」],

    [贝叶斯], [Bayes / Bayesian], [正文统一用中文，保留「贝叶斯定理」等固定名],
    [矩母函数], [MGF], [记作$M(t)$],
  ),
  caption: "主用术语对照",
)

== 记号表

#figure(
  table(
    columns: (1fr, 3.4fr),
    align: (left + horizon, left + horizon),
    inset: 0.45em,
    stroke: table-three-line(rgb("000")),
    table.header([*记号*], [*含义*]),
    [$𝔼[X], "Var"(X), "Cov"(X, Y), "Corr"(X, Y)$],
    [期望、方差、协方差、相关系数],

    [$𝒩(μ, σ^2), "Bern"(p), "Bin"(n, p), "Pois"(λ)$],
    [正态、Bernoulli、二项、Poisson 分布],

    [$"Expo"(λ), "Unif"(a, b), "dUnif"(C), "Geom"(p)$],
    [指数、连续均匀、离散均匀、几何分布],

    [$"NBin"(r, p), "HGeom"(N, M, n), "NHGeom"(N, M, r)$],
    [负二项、超几何、负超几何分布],

    [$"Beta"(a, b), "Gamma"(a, λ)$], [Beta、Gamma 分布（$λ$为速率参数）],
    [$χ^2_n, t_n, F(m, n)$], [卡方、$t$、$F$ 分布],
    [$S_n^2, S_n, "SEM"$],
    [无偏样本方差、样本标准差、均值标准误差（$S_n / sqrt(n)$）],

    [$M(t), φ_X(t)$], [矩母函数与特征函数],
    [$H(X), H(p, q), D_("KL")(p||q), D_("JS")(p||q)$],
    [信息熵、交叉熵、KL 散度、JS 散度],

    [$θ, η, T(x), A(η), Z(θ)$],
    [原参数、自然参数、充分统计量、对数配分函数、配分函数（$Z = e^A$）],
  ),
  caption: "常用记号",
)

= 组合恒等式的故事证明
<讲述证明扩展>

本节收集组合恒等式的「讲述证明」：不靠代数变形，而是对同一个计数问题给出两种数法，从而得到恒等式。

== 抽样级数

- 案例1

$ sum_(k=0)^n binom(n, k)^2 = binom(2n, n) $

*证*：从$n$名男生与$n$名女生中选$n$人，按其中男生人数$k$分类，得$sum_(k=0)^n binom(n, k)binom(n, n-k) = sum_(k=0)^n binom(n, k)^2$。

- 案例2

$ sum_(k=1)^n k binom(n, k)^2 = n binom(2n-1, n-1) $

*证*：从$n$名男生与$n$名女生中选$n$人并指定一名男生为队长：按男生人数$k$分类，选法共$k binom(n, k)^2$种；先选队长（$n$种）再从余下$2n-1$人中选$n-1$人，共$n binom(2n-1, n-1)$种。

- 案例3（曲棍球棒恒等式）

$ sum_(i=k)^n binom(i, k) = binom(n+1, k+1) $

*证*：从编号$1, …, n+1$的队员中选$k+1$人，按其中编号最大者$i+1$分类：其余$k$人从编号$1, …, i$中选出，共$binom(i, k)$种。

- 案例4（Vandermonde 恒等式）

$ sum_(j=0)^k binom(m, j)binom(n, k-j) = binom(m+n, k) $

*证*：从$m$名男生与$n$名女生中选$k$人，按其中男生人数$j$分类。

== 自然数级数

- 案例1

$ sum_(i=1)^n i = binom(n+1, 2) $

*证*：从$n+1$人中任选两人，按其中编号较大者的编号$i+1$分类：较小者可从编号$1, …, i$中任选，共$i$种。

- 案例2

$ sum_(i=1)^n i^3 = 6 binom(n+1, 4) + 6 binom(n+1, 3) + binom(n+1, 2) $

*证*：由$i^3 = 6 binom(i, 3) + 6 binom(i, 2) + binom(i, 1)$，对$i = 1, …, n$求和，再用曲棍球棒恒等式$sum_(i=1)^n binom(i, r) = binom(n+1, r+1)$即得。

- 案例3

$ product_(i=1)^n(2i - 1) = frac((2n)!, 2^n⋅n!) $

*证*：$2n$个人两两配对的方式数：先选一人有$2n-1$种搭档，余下$2n-2$人中再选一人有$2n-3$种搭档，依此类推得$(2n-1)(2n-3)⋯1$；另一方面，先排$2n$人再按相邻两两配对，除以配对内部次序$2^n$与配对间次序$n!$，得$(2n)!/(2^n n!)$。

= 习题

+ 用组合故事证明$sum_(k=0)^n binom(n, k)^2 = binom(2 n, n)$。
+ 证明曲棍球棒恒等式$sum_(i=r)^n binom(i, r) = binom(n + 1, r + 1)$。
+ 证明$sum_(i=1)^n i^2 = n(n + 1)(2n + 1) / 6$。
+ 用二项式定理证明$sum_(k=0)^n binom(n, k) = 2^n$。
