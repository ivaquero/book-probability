#import "@preview/qooklet:0.7.2": *
#import "@preview/physica:0.9.8": *
#import "@preview/subpar:0.2.2": grid as sgrid

#let info = toml("info.toml").global

// code() 双形态兼容：外置长代码用 #code(read("python/…")) 引入的是字符串，
// 走 raw() 分支；内联短代码已改用 Typst 原生裸围栏（见 04 章新风格），不经过这里。
// 保留 qooklet 原版同样的灰底圆角样式。
#let code(text, lang: "python", breakable: true, width: 100%) = block(
  fill: rgb("#F3F3F3"),
  stroke: rgb("#DBDBDB"),
  inset: (x: 1em, y: 1em),
  outset: -.3em,
  radius: 5pt,
  spacing: 1em,
  breakable: breakable,
  width: width,
  raw(text, lang: lang, align: left, block: true),
)
