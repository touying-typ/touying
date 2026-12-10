---
sidebar_position: 15
---

# Pinit

[Pinit](https://github.com/OrangeX4/typst-pinit/) は、ページ上の絶対位置や、文章中の「ピン」を基準にした相対位置に要素を配置します。スライド上に矢印や説明を付けるのに便利です。特別なことは何も必要ありません。以下の長めの例で示すように、`#pause`、`#uncover`、`#only` はピンやコマンドとそのまま組み合わせて使えます。

```example
#import "@preview/pinit:0.2.2": *

#set text(size: 24pt)

A simple #pin(1)highlighted text#pin(2).

#pinit-highlight(1, 2)

#pinit-point-from(2)[It is simple.]
```

詳しくは、pinitの[数式の例](https://github.com/OrangeX4/typst-pinit/blob/main/examples/equation-desc.typ)を参照してください。

## アニメーションと組み合わせる

`#pause` のたびに次のピン、ハイライト、矢印が現れる、長めのスライドです。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/pinit:0.2.2": *

#show heading: set text(weight: "regular")
#show heading: set block(above: 1.4em, below: 1em)
#show heading.where(level: 1): set text(size: 1.5em)

// 便利な関数
#let crimson = rgb("#c00000")
#let greybox(..args, body) = rect(fill: luma(95%), stroke: 0.5pt, inset: 0pt, outset: 10pt, ..args, body)
#let redbold(body) = {
  set text(fill: crimson, weight: "bold")
  body
}
#let blueit(body) = {
  set text(fill: blue)
  body
}

#show: simple-theme.with(aspect-ratio: "4-3")

// 本体
#set heading(offset: 0)

== Asymptotic Notation: $O$

Use #pin("h1")asymptotic notations#pin("h2") to describe asymptotic efficiency of algorithms.
(Ignore constant coefficients and lower-order terms.)

#pause

#v(1em) //内容を自由に動かしても、正しい位置からずれない

#greybox[
  Given a function $g(n)$, we denote by $O(g(n))$ the following *set of functions*:
  #redbold(${f(n): "exists" c > 0 "and" n_0 > 0, "such that" f(n) <= c dot g(n) "for all" n >= n_0}$)
]

#pinit-highlight("h1", "h2")

#pause
#v(1em)
$f(n) = O(g(n))$: #pin(1)$f(n)$ is *asymptotically smaller* than $g(n)$.#pin(2)

#pause

$f(n) redbold(in) O(g(n))$: $f(n)$ is *asymptotically* #redbold[at most] $g(n)$.

#only("4-", pinit-line(stroke: 3pt + crimson, start-dy: -0.25em, end-dy: -0.25em, 1, 2))

---

#block[Insertion Sort as an #pin("r1")example#pin("r2"):]

- Best Case: $T(n) approx c n + c' n - c''$ #pin(3)
- Worst case: $T(n) approx c n + (c' \/ 2) n^2 - c''$ #pin(4)

#pinit-rect("r1", "r2")

#pause

#pinit-place(3, dx: 15pt, dy: -15pt)[#redbold[$T(n) = O(n)$]]
#pinit-place(4, dx: 15pt, dy: -15pt)[#redbold[$T(n) = O(n)$]]

#pause
#v(2em)
#blueit[Q: Is $n^(3) = O(n^2)$#pin("que")? How to prove your answer#pin("ans")?]

#pause

#pinit-point-to("que", fill: crimson, redbold[No.])
#pinit-point-from("ans", body-dx: -150pt, offset-dx:5pt, offset-dy:60pt)[
  Show that the equation $(3/2)^n >= c$ \
  has infinitely many solutions for $n$.
]
```
