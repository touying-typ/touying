---
sidebar_position: 15
---

# Pinit

[Pinit](https://github.com/OrangeX4/typst-pinit/) 可以按页面上的绝对位置，或相对于文本中的“图钉”（pins）来放置内容，是在幻灯片上制作箭头和说明的便捷方式。无需任何特殊设置：`#pause`、`#uncover` 和 `#only` 都能与它的图钉和命令一起工作，下面较长的示例就展示了这一点。

```example
#import "@preview/pinit:0.2.2": *

#set text(size: 24pt)

A simple #pin(1)highlighted text#pin(2).

#pinit-highlight(1, 2)

#pinit-point-from(2)[It is simple.]
```

更多内容请参阅 pinit 的[公式示例](https://github.com/OrangeX4/typst-pinit/blob/main/examples/equation-desc.typ)。

## 配合动画

下面是一张较长的幻灯片，其中每个 `#pause` 都会带出下一个图钉、高亮或箭头：

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#import "@preview/pinit:0.2.2": *

#show heading: set text(weight: "regular")
#show heading: set block(above: 1.4em, below: 1em)
#show heading.where(level: 1): set text(size: 1.5em)

// Useful functions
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

// Main body
#set heading(offset: 0)

== Asymptotic Notation: $O$

Use #pin("h1")asymptotic notations#pin("h2") to describe asymptotic efficiency of algorithms.
(Ignore constant coefficients and lower-order terms.)

#pause

#v(1em) // 我们可以随意移动内容，而它们不会因此偏离正确的位置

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
