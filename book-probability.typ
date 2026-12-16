#import "lib/lib.typ": *

#cover(info)
#contents(depth: 1, info: info)

#let chapter(filename) = {
  include filename
  context counter(heading).update(0)
}

#chapter("01-概率与计数.typ")
#chapter("02-离散随机分布.typ")
#chapter("03-期望与方差.typ")
#chapter("04-连续随机分布.typ")
#chapter("05-矩.typ")
#chapter("06-联合分布.typ")
#chapter("07-条件期望与方差.typ")
#chapter("08-分布变换.typ")
#chapter("09-极限定理.typ")
#chapter("10-指数分布族.typ")
#chapter("11-概率与分布.typ")
#chapter("12-统计量与采样.typ")
#chapter("13-参数估计.typ")
#chapter("14-参数检验.typ")
#chapter("15-非参数检验.typ")
#chapter("16-回归分析.typ")
#chapter("A-概率统计.typ")
