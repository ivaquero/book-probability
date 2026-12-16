# 极简概率导论

![code size](https://img.shields.io/github/languages/code-size/ivaquero/book-probability.svg)
![repo size](https://img.shields.io/github/repo-size/ivaquero/book-probability.svg)

本仓库基于我一直在迭代的概率导论教案，目标是希望其具有如下特点

- 循序渐进：从集合与计数、条件概率出发，经离散/连续分布、期望与矩、联合分布与分布变换，一路到极限定理与指数分布族
- 主线清晰：以「分布族 — 变换 — 极限」为骨架组织内容，尽量减少碎片化的公式罗列
- 面向应用：「指数分布族」与共轭先验、充分统计量为统计建模提供概率基础；第 11–14 章把概率工具落到统计推断上（参数估计、参数/非参数检验、回归分析），并附可运行的 Python 片段

> 说明：正文中的分布/模拟图由仓库根的 `python/` 绘图包生成后纳入 `images/`（一图一函数、参数可覆盖、可整册重绘），数据表位于 `data/`。

## 内容结构

| 章节 | 主题               |
| ---- | ------------------ |
| 01   | 概率与计数         |
| 02   | 离散随机分布       |
| 03   | 期望与方差         |
| 04   | 连续随机分布       |
| 05   | 矩                 |
| 06   | 联合分布           |
| 07   | 条件期望与方差     |
| 08   | 分布变换           |
| 09   | 极限定理           |
| 10   | 指数分布族         |
| 11   | 参数估计           |
| 12   | 参数检验           |
| 13   | 非参数检验         |
| 14   | 回归分析           |
| A    | 附录：概率统计     |
| B    | 附录：习题参考答案 |

## 构建

### 依赖软件

- [Typst](https://github.com/typst/typst)（本项目在 0.15.x 下验证编译）
- 中文字体：模板默认字体名为 `Kaiti SC`（楷体）。若本机未安装该字体会在编译时出现 `unknown font family` 告警，不影响出 PDF；可安装任一 CJK 字体，或用 `typst compile --font-path <dir>` 指定字体目录。

### 克隆官方仓库

为保证正常编译，请参考 [typst-packages](https://github.com/typst/packages) 上的说明，在如下路径下克隆 `typst-packages` 仓库

- Linux：
  - `$XDG_DATA_HOME`
  - `~/.local/share`
- macOS：`~/Library/Application Support`
- Windows：`%APPDATA%`

```shell
cd [above-path]
git clone --depth 1 --branch main https://github.com/typst/packages typst
```

### 编译

```shell
typst compile book-probability.typ book-probability.pdf
```

入口文件 `book-probability.typ` 通过 `chapter()` 宏逐章 `include` 根目录下的 `NN-*.typ`，并在每章结束后重置章节计数；公共依赖与文档信息集中在 `lib/`。

### 使用模版

本项目排版基于 [qooklet](https://github.com/ivaquero/typst-qooklet) 模板。每章起首的写法如下：

```typst
#import "lib/lib.typ": *
#show: chapter-style.with(title: "概率与计数", info: info)
```

参数 `info` 来自一个 TOML 文件，用于传入文档元信息（使用默认值意味着下列信息为空）。本仓库的 `lib/info.toml` 形如

```toml
[global]
    title = "极简概率导论"
    author = "ivaquero"
    footer = "ivaquero"
    header = "极简概率导论"
    lang = "zh"
```

读取方式：

```typst
#let info = toml("lib/info.toml").global
```

详情见 [qooklet](https://github.com/ivaquero/typst-qooklet)

## 绘图脚本

正文插图由仓库根的 `python/` 包生成：**一个主题一个模块，一张图一个函数**，函数的关键字默认值就是书里那张图的参数（不再有第二份 TOML 配置）。

- 依赖：`uv sync`（matplotlib / numpy / scipy / networkx，见 `pyproject.toml`）
- 命名规则：`@chart("<topic>/<name>")` → `images/<topic>/<topic>-<name>.png`；文件名不含 `_`、最多 2 个 `-`、只有扩展名一个 `.`，多余分隔符直接拼接
- 输出分辨率：`_io.DEFAULT_DPI = 150`，单次可用 `--dpi` 覆盖
- 主题模块：`distrib / funcs / metric / trials`

## 约定规范

### 插图

- 图片路径一律由 chart id 推导（`images/<topic>/<topic>-<name>.png`），绘图脚本里不写死文件名
- 加一张新图：在对应主题模块里写一个 `@chart("<topic>/<name>")` 的 `make_*` 函数，然后 `uv run python -m python.cli render <topic>/<name>`
- 章节里引用图片只允许 `images/` 下的规范路径，提交前跑一次 `check`
- 讲义导入的静态图（流程图、手绘图等）不属 `@chart`：把路径加进 `python/_static.py` 的 `STATIC_ASSETS`，并将 PNG 提交到 `images/`；`check` 仍会报静态图缺失或新出现的未登记 PNG
- 图注里要写公式时用 `caption: [ ... ]`（内容），不要用 `caption: " ... "`（字符串不会解析数学）

### 代码块

- 内联短代码（< 10 行）直接用 Typst 裸围栏：代码写 ` ```python … ``` `，输出紧跟 ` ```text … ``` `；裸围栏里引号**不要转义**（写 `f"..."`，不写 `f\"...\"`，否则投屏会显示反斜杠）
- 超过 10 行的代码外置到 `python/ex<章号>_<主题>.py`，正文写 `#code(read("python/exNN_主题.py"))`（`lib/lib.typ` 的 `code()` 给外置块套灰底圆角底框）
- 片段应与 `python/<topic>.py` 中对应 `make_*` 的算法一致；图仍由脚本生成，不靠截图

### 记号

- 期望 `$𝔼[·]$`；方差 `$"Var"(·)$`；协方差/相关系数 `$"Cov"$`、`$"Corr"$`
- 正态分布 `$𝒩(μ, σ^2)$`（第二参数为方差）
- 分布名用正体并只引名称，如 `$"Bin"(n, p)$`、`$"Gamma"(a, λ)$`；随机变量用斜体
- 随机向量 `$𝑿$`、均值向量 `$𝝁$`、协方差矩阵 `$𝜮$`（粗体）
- 微分用 `$dd(x)$`，偏导用 physica 的 `$pdv$`
- 样本均值 `$macron(X_n)$`，无偏样本方差 `$S_n^2$`（除以 $n-1$）

### 矩阵与向量

- 矩阵
  - `[]` 括号
  - 加粗斜体，大写
- 向量
  - `[]` 括号
  - 加粗斜体，小写
