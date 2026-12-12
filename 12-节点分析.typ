#import "lib/lib.typ": *

#show: chapter-style.with(title: "节点分析", info: info)

第 11 章关心整张图的形态，本章下沉到单个顶点：一个节点有多重要、离其他节点有多远、是否处在群体之间的要道上。中心度没有唯一定义，不同的加权方式给出不同答案，因而必须先明确「重要」指什么。

= 自我网络

#definition(ctext("自我网络 ego-network"))[
  以焦点顶点$u$为中心、由$u$及其全部邻点（分身，alters）以及这些邻点之间的边构成的子图，记作$G_u$。
]

全网分析看结构（密度、间距、聚类），自我网络分析看关系内容，尤其是关系的多联性（multiplexity）：只有一个维度的边称为单联（uniplex），有一个以上维度者为多联（multiplex），通常多联比单联更强、更稳定。自我网络的规模由分身数决定；同一组分身若彼此相连，便构成一个组件，其内部密度明显高于对外的连接密度。改变焦点顶点，即可在整个网络上巡航。

#figure(
  image("images/network/network_ego_network.png", width: 84%),
  caption: "由会员数据投影出的 12 人网络（左）与焦点为 4 的自我网络（右）：分身 5 人，内部密度 0.60 高于全图 0.33。",
)

#code("import networkx as nx

g = nx.Graph()
g.add_edges_from([(1, 2), (1, 3), (2, 3), (1, 4), (4, 5), (4, 6), (5, 6)])
ego = nx.ego_graph(g, 4, radius=1)          # 焦点 4 及其邻点
nx.density(g), nx.density(ego)              # 0.33, 0.60")


= 二分图与隶属结构

#definition(ctext("二分图"))[
  图$G = (V, E)$的顶点集可划分为两个不相交子集$V_1$、$V_2$，使得每条边的两端分属两侧，即$E ⊆ V_1 × V_2$。
]

两侧元素个数相等时称平衡二分图（balanced）；两侧顶点的度分别相同时称双正则（biregular）。二分图本身不含同侧连边，故密度、完备性等指标不能直接套用单模网络的公式；把二分图投影到某一侧即得单模网络，见第 14 章。

= 中心度

以下均在简单无向图$G = (V, E)$（$|V| = n$）上讨论，$N(i)$记$i$的邻集。

== 度中心度

#definition(ctext("度中心度"))[
  $d(i) = sum_(j ∈ V) m_(i j)$，其中$m_(i j) = 1$表示$i$与$j$相连，否则为$0$；标准化形式为$d(i) / (n - 1)$。
]

它是局部指标：邻点越多，节点越能独立于他人触达网络的大部分区域，可视为「人气」的度量。有向图需区分内中心度（in-degree）与外中心度（out-degree），二者刻画「被追捧」与「主动连接」两种完全不同的位置。社会化网络的度分布常呈幂律（见第 11 章 BA 模型），故极少数节点拥有绝大多数连边，度中心度的分布随之高度右偏。

== 近中心度

#definition(ctext("近中心度"))[
  $C(i) = sum_(j ∈ V) d(i, j)$为$i$到其余顶点的测地距离之和；标准化取$c(i) = (n - 1) / C(i)$，值越大越「靠近」全图。
]

近中心度是到达能力的度量：得分高的节点把信息散播到全网所需步数最少。因为它建立在最短路径之上，在大网络中区分度会下降——几乎所有节点的$c(i)$都彼此接近，这正是第 11 章小世界效应（$L ∼ log n$）的直接后果。

== 间中心度

#definition(ctext("间中心度"))[
  $b(i) = sum_(j ≠ k ≠ i) g_(j i k) / g_(j k)$，其中$g_(j k)$是$j$到$k$的最短路径条数，$g_(j i k)$是其中经过$i$的条数；常除以$binom(n - 1, 2)$归一。
]

间中心度衡量中介作用：高得分节点在其他群体之间形成桥梁，从而控制信息流。它与「结构洞」「桥节点」（见下文及第 13 章）密切相关，但含义不同——间中心度是全网指标，需要统计所有点对。

#figure(
  image("images/network/network_centrality_panels.png", width: 96%),
  caption: "同一张 Krackhardt 风筝图上三种中心度的排序差异：风筝的稠密端胜在度与近，链状节点 G 胜在间。",
)

Krackhardt 风筝图（kite graph）由两组顶点构成：0–6 号顶点相互稠密连接，7–9 号呈链状，共 10 顶点 18 边，是展示三种中心度分歧的标准算例。

#code("from operator import itemgetter

g = nx.krackhardt_kite_graph()
for name, cent in (
    (\"degree\", nx.degree_centrality(g)),
    (\"closeness\", nx.closeness_centrality(g)),
    (\"betweenness\", nx.betweenness_centrality(g)),
):
    print(name, sorted(cent.items(), key=itemgetter(1), reverse=True)[:3])")


输出中节点 3 的度中心度最高（$0.667$），而链上的节点 7 在三类指标里都排在末位附近——同一张图、三种「重要」。

== 特征向量中心度与 PageRank

#definition(ctext("特征向量中心度"))[
  取邻接矩阵$𝑨$的最大特征值对应的特征向量$𝒙$（$𝑨 𝒙 = λ 𝒙$），令节点得分$x_i$。它度量的是「与重要节点相连」的程度。
]

PageRank 是该思想在有向图上的变体：页面重要性由指向它的页面之重要性按出度分摊而来

$ "PR"(u) = (1 - α) / N + α sum_(v: (v, u) ∈ E) "PR"(v) / d_"out"(v), $

其中$α ∈ (0, 1)$为阻尼系数（常用$0.85$），$N$为节点总数。迭代直到$‖𝒑^(t) - 𝒑^(t-1)‖$小于容差即收敛；随机跳转项$(1-α)/N$保证链条遍历、解唯一。若连边对称，则 PageRank 与节点度成比例，因此它只对非对称网络给出非对称的结论。

#figure(
  image("images/network/network_pagerank.png", width: 84%),
  caption: "风筝图改为有向后的 PageRank：节点大小与右侧排序一致，被多个稠密页指向的 A 居首。",
)

#code("g = nx.DiGraph()
g.add_edges_from([(\"B\", \"A\"), (\"C\", \"A\"), (\"C\", \"B\"), (\"D\", \"B\"),
                  (\"E\", \"D\"), (\"F\", \"A\"), (\"F\", \"E\"), (\"G\", \"D\")])
nx.pagerank(g, alpha=0.85)")


= 基于路径的其他指标

== 离心度、直径与半径

#definition(ctext("离心度"))[
  $e(u) = max_(v ∈ V) d(u, v)$，即$u$到最远顶点的跳数。全网直径$"diam"(G) = max_u e(u)$、半径$"rad"(G) = min_u e(u)$，达到半径的顶点称为中心。
]

离心度是逐节点的，比直径、密度这类全网指标更细：它说明信息从该点出发需要多少步才能抵达最远处。若某顶点不可达，距离记为$∞$，此时通常只在连通分量内计算。

#figure(
  image("images/network/network_eccentricity.png", width: 76%),
  caption: "8 顶点 8 边示例图：颜色表示离心度，直径为 4（端点 A、E），D 的离心度为 2 即是半径。",
)

== 桥节点与弱连带

#definition(ctext("桥（cut edge）与割点"))[
  若删去边$(i, j)$后图不再连通，则该边是桥；删去顶点$v$后组件数增加，则$v$是割点。
]

Granovetter（1973）指出，正因为朋友往往互为朋友，与不相识群体相连的那个人才是桥：桥的意义在于压缩节点间的总距离、加快全网传播。寻找桥接位置的传统做法是用间中心度，但桥接关心的既非纯外围也非纯中心，而是「中间位置」——这些顶点在扩散过程中充当中继，值得加强以维持内聚。两种指标在网络结构均匀时可能指向同一批顶点。

#figure(
  image("images/network/network_bridge.png", width: 76%),
  caption: "两个六顶点稠密块仅由边 C—J 相连：该边是桥，C 与 J 的间中心度因而远高于其他顶点。",
)

#code("g = nx.barbell_graph(6, 0)          # 两个完全图由一条边相接
nx.has_bridges(g), list(nx.bridges(g))
nx.betweenness_centrality(g)")


= 指标的选择

同一张图上不同指标各有分工，选择取决于研究问题而非计算便利：

- 度中心度：人气，决定局部扩散的起始速度；
- 近中心度：到达能力，信息传遍全网的速度；
- 间中心度：中介性，谁在替别人传话；
- 特征向量中心度 / PageRank：相关重要性，谁与最有影响力者最近。

计算复杂度也分层。度中心度只需数边，$O(d_i)$；近中心度与间中心度要对每个源点跑最短路径，无向图上为$O(n (n + m))$，带权则约$O(m log m)$每源点；特征向量中心度按$O(n d̄)$每次迭代（$d̄$为平均度），在超大网络上开销可观。
