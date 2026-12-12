#import "lib/lib.typ": *

#show: chapter-style.with(title: "群分析", info: info)

中心度识别的是个人，本章转向子图与群体：什么力量把一些顶点聚在一起，又是什么把网络撕成若干块。内聚子群（cohesive subgroup）内的联系比对外更频繁，因而往往在信念与行为上也更同质。

= 内聚子群

#definition(title: [内聚子群])[
  顶点子集$S ⊆ V$导出子图$G[S]$，若$S$内部联系比$S$与外部更紧密（密度更高、可达性更强），则称$S$为内聚子群。
]

群成员之间的联系既可由直接联系形成，也可由联合的群成员间接形成；个体与群体联系越紧，受群体规范的影响越大。识别内聚子群的意义在于它们是潜在的社会簇，常用的三种结构判据是团体（clique）、$m$-slice 与 $k$-core。内聚子群大多出现在无向网络中。

== 团体

#definition(title: [团体（clique）])[
  团是$G$的完全子图，即$S$内任意两点均相连；极大团（maximal clique）指不再被任何其他团包含的团；团数（clique number）$ω(G)$是最大团的阶。
]

完全图$K_n$的边数为$binom(n, 2)$，故团内密度恒为$1$。求所有极大团是 NP 难问题，实践中规模稍大就要改用近似判据。

#figure(
  image("images/network/network_clique.png", width: 76%),
  caption: "风筝图上的极大团：颜色给出各极大团的首次归属，重叠顶点属于先出现的团。",
)

== m-slice 与 k-core

#definition(title: [$m$-slice])[
  由倍率（重数）不小于$m$的边及其端点构成的最大子网。倍率为$0$的边即不存在，孤立顶点属$0$-slice。
]

$m$-slice 只约束边，不保证子网内顶点之间都以最小倍率相连，因此被视作内聚的是其元素而非 slice 本身。

#definition(title: [$k$-core])[
  无向图$G$的$k$-core 是极大的子图，其中每个顶点的度都不小于$k$；它可通过反复删除度小于$k$的顶点得到。
]

$k$-core 不保证内聚（子图未必连通），但它标出了团状结构所在的区域，是快速筛掉外围顶点的常用手段。

#figure(
  image("images/network/network_kcore.png", width: 76%),
  caption: "34 顶点社交网络的 k-core 分解：2-core、3-core、4-core 逐层收缩出稠密内核。",
)

= 聚集度量

== 聚类系数

#definition(title: [节点聚类系数])[
  设$T_i$为经过$i$的三角形数，$k_i$为$i$的度，则

  $ C_i = binom(k_i, 2)^(-1) T_i = 2 T_i / [k_i (k_i - 1)]. $
]

$C_i$正是「$i$的两个邻居彼此也是邻居」的概率，取值在$[0, 1]$。全网平均聚类定义为$C = (1/n) sum_(i ∈ V) C_i$。社会网络$C$值较高，配合较短的特征路径长度即表现为小世界现象（见第 11 章）。

#code("import networkx as nx

g = nx.karate_club_graph()
nx.clustering(g)              # 每个顶点的 C_i
nx.average_clustering(g)      # 全网平均 C")


最坏情况下逐点计算为$O(n^2)$；用邻接矩阵的快乘可在$O(n^(2.376))$时间与$O(n^2)$空间内完成三元组计数。二部图中不存在三角形，聚类系数恒为$0$。

#figure(
  image("images/graphs/graphs_clustering_bars.png", width: 76%),
  caption: [WS 图上各顶点的$C_i$（柱）与全网均值$C$（虚线）：局部聚集并不均匀。],
)

== 传递性

#definition(title: [传递性])[
  $"Trans" = 3 × ("三角形数") / ("连通三元组数")$，即全网闭合三元组所占比例。
]

乘以$3$是因为每个三角形为图中贡献三个连通三元组（分别以三个顶点为中心）。传递性为$1$表示所有可能的边都存在；真实社会网络多落在$[0.3, 0.6]$之间。它与聚类系数同质——每个顶点的传递性度量的都是三角形相对频率，故常把全网传递性称为全网聚类系数。

#figure(
  image("images/network/network_transitivity.png", width: 84%),
  caption: "闭合三元组与开放三元组：朋友的朋友是否互为朋友，决定传递性高低。",
)

== 核度

#definition(title: [核度 coreness])[
  顶点$v$的核度$c(v)$是它所属的最大$k$使得$v$落在$k$-core 中，即$c$-核而不在$(c + 1)$-核。
]

核度给出顶点与网络连接的强度分层，按层作图既便于可视化，也可直接用于划分核心与外围（见第 14 章）。

= 结构推断

== 三元分析

#definition(title: [三元体 triad])[
  三个顶点及其之间全部有向边构成的子图，称为三元体；若不能再向其中加入顶点，则称完整三元体。
]

两个完整三元体可共享顶点而重叠，例如$A, D, E$与$B, C, E$通过$E$相连。在社交语境下，重叠的派系代表重叠的社交圈：三人共享信息与规范、通过反馈建立信任、由第三人缓和矛盾，其表现更像一个群体而非三个个体。

对简单有向图，三个顶点之间的每条有序对可有三种状态（无、正、反），故理论上$3^3 = 27$种，按同构归并得$16$类，用 M-A-N 三个字母编码：$M$为互惠二元体数、$A$为非对称二元体数、$N$为空二元体数；再附一个字母指示非对称选择的方向（$D$向下、$U$向上、$C$循环、$T$过渡）。知道有向网络中三元体的类型分布，可推断整体结构——例如传递三元体中，每条长度为$2$的路径都由起点指向终点的弧封闭。

#figure(
  image("images/network/network_triad_census.png", width: 92%),
  caption: "16 种有向三元体的同构类：003 空、300 全互惠，中间的 021、111、030、120、201 各族按方向再分。",
)

== 结构洞与经纪性

#definition(title: [结构洞])[
  若顶点$i$的两个邻居之间没有直接连边，则$i$的自我网络中存在一个结构洞。
]

在组织中，能把两个以上互不相通的部门联系起来的人，往往拥有更多重要性与声望。经纪性（brokerage）关注的正是作为交换渠道的社会关系：它度量自我在三元体中诱导并利用双方竞争的能力，也度量自我借助或制造冲突发挥作用的潜力。结构洞越多，可发挥的中介作用越大。

与经纪性配对的概念是聚合约束（aggregate constraint）：某顶点所有边的二元约束之和。约束越大，经纪人可操作的空间越小——现实中受约束少的员工更可能晋升，受约束少的部门利润更高。

= 模型分割

== 层次聚类与块模型

层次聚类先把最相似的顶点配成一对，再合并下一对最相似的顶点或簇，反复进行直到全部顶点入簇，生成的二叉树结构可截断成任意数目的分组。

#definition(title: [块模型])[
  给定顶点集的一个划分$π$（把$V$分成互不相交的块$S_1, …, S_k$），把每个块缩成一个顶点、按块间连边聚合成新图，得到的像矩阵（image matrix）与聚合图称为块模型。
]

块模型是大网络的缩小版，用于检测内聚、核心/外延与排名等结构特征，特别适合小型稠密社会网络。实现时要么已知像矩阵与允许的块类型、据此匹配，要么从网络出发搜索能最好刻画结构的划分。

#figure(
  image("images/network/network_blockmodel.png", width: 92%),
  caption: "路径图按对折成块模型：左为按块重排的邻接矩阵，右为商图（像矩阵的图形式）。",
)

#code("g = nx.path_graph(10)
partition = [[0, 1], [2, 3], [4, 5], [6, 7], [8, 9]]
q = nx.quotient_graph(g, partition, relabel=True)
q.nodes, q.edges                 # 折叠后的像图")


== 模块性

#definition(title: [模块性 Q])[
  对划分$π$，

  $ Q = (|E_"in"| - |E_"in-R"|]) / |E|, $

  其中$|E_"in"| $是同一社区内部的边数，$|E_"in-R"| $是随机重连后同类边数的期望。
]

等价地，对加权图有常用形式

$ Q = 1 / (2 m) sum_(i j) [a_(i j) - k_i k_j / (2 m)] δ(c_i, c_j), $

其中$a_(i j)$为边权、$k_i$为顶点$i$的加权度、$m$为总边权、$δ$为 Kronecker 记号，当$c_i = c_j$时取$1$。$Q$介于$-0.5$与$+1$之间，高分表示良好的群落划分。Newman 与 Girvan（2003）提出的方法分两步反复进行：迭代地移除边（divisive）使网络分裂，并在每次删除后重算跨群边的间中心度（recalculation），直到全局模块性达到最大。

#figure(
  image("images/network/network_modularity.png", width: 84%),
  caption: "四块 planted partition：按真实块划分的 Q 明显高于随机标签的 Q。",
)

== 卢浮方法

卢浮方法（Louvain method，Blondel 等）针对大型网络，同样以模块性最大为目标：先在当前图上做局部模块性优化得到小群落，再把每个群落缩成一个顶点重复上一过程。它是贪婪启发式算法，可扩展到$10^(9)$条边（约$10^6$个顶点）量级，运行时间为$O(n log n)$。由于枚举全部划分的模块性并不现实，实际使用逐层贪婪近似——理论上继续优化仍可能提高分组质量。

#code("from networkx.algorithms.community import louvain_communities

communities = louvain_communities(g, seed=42)
nx.community.modularity(g, communities)")

