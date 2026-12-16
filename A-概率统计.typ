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
    [$ln(a, b)$], [$frac(b - a, ln b - ln a)$], [$frac(b^2 - a^2, 2 ln frac(b, a)) - (frac(b - a, ln frac(b, a)))^2$],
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
    [示性函数], [indicator function], [记作$I_A$或$I(A)$，不用「指示性随机变量」],
    [团体], [clique], [不用「派系」],
    [双模网络 / 单模网络], [bipartite / one-mode], [不用「二模」「一模」],
    [同嗜性], [homophily], [描述「相似者相连」时不用「同质性」],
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
    [$𝔼[X], "Var"(X), "Cov"(X, Y), "Corr"(X, Y)$], [期望、方差、协方差、相关系数],
    [$𝒩(μ, σ^2), "Bern"(p), "Bin"(n, p), "Pois"(λ)$], [正态、Bernoulli、二项、Poisson 分布],
    [$"Expo"(λ), "Unif"(a, b), "dUnif"(C), "Geom"(p)$], [指数、连续均匀、离散均匀、几何分布],
    [$"NBin"(r, p), "HGeom"(N, M, n), "NHGeom"(N, M, r)$], [负二项、超几何、负超几何分布],
    [$"Beta"(a, b), "Gamma"(a, λ)$], [Beta、Gamma 分布（$λ$为速率参数）],
    [$χ^2_n, t_n, F(m, n)$], [卡方、$t$、$F$ 分布],
    [$S_n^2, S_n, "SEM"$], [无偏样本方差、样本标准差、均值标准误差（$S_n / sqrt(n)$）],
    [$M(t), φ_X(t)$], [矩母函数与特征函数],
    [$H(X), H(p, q), D_("KL")(p||q), D_("JS")(p||q)$], [信息熵、交叉熵、KL 散度、JS 散度],
    [$θ, η, T(x), A(η), Z(θ)$], [原参数、自然参数、充分统计量、对数配分函数、配分函数（$Z = e^A$）],
    [$"deg"(v), d(i, j), L, C, C_i, Q$], [顶点度、测地距离、平均路径长度、聚类系数、顶点聚类系数、模块性],
  ),
  caption: "常用记号",
)
