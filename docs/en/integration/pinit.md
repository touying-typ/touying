---
sidebar_position: 15
---

# Pinit

[Pinit](https://github.com/OrangeX4/typst-pinit/) places things by absolute position on the page and relative to "pins" in the text. It is a convenient way to make arrows and explanations on slides. Nothing special is needed: `#pause`, `#uncover` and `#only` work with its pins and commands, as the longer example below shows.

```example
#import "@preview/pinit:0.2.2": *

#set text(size: 24pt)

A simple #pin(1)highlighted text#pin(2).

#pinit-highlight(1, 2)

#pinit-point-from(2)[It is simple.]
```

See the [equation example](https://github.com/OrangeX4/typst-pinit/blob/main/examples/equation-desc.typ) of pinit for more.

## With animation

A longer slide in which every `#pause` brings the next pin, highlight or arrow:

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

#v(1em) //we can shift content around freely without it being no longer at the right place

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
