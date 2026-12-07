---
sidebar_position: 11
---

# Lilaq

[Lilaq](https://lilaq.org/) is a plotting package that is built on Typst alone, not on CeTZ.

To show the series of a diagram one by one, make a reducer for `lq.diagram`. You pass the series as arguments, and put `pause` between them. A series that has not come yet is not drawn, but the axes already have their final size, so nothing jumps when it appears:

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/lilaq:0.6.0" as lq

#let lilaq-diagram = touying-reducer.with(
  reduce: lq.diagram,
  cover: item => item + (plot: (..) => none, label: none),
)

#show: simple-theme.with(aspect-ratio: "16-9")

== A Diagram

#lilaq-diagram(
  width: 10cm, height: 6cm,
  lq.plot((1, 2, 3, 4), (1, 4, 2, 3), label: [Series A]),
  pause,
  lq.bar((1, 2, 3), (2, 3, 1), label: [Bars]),
  pause,
  lq.hlines(2.5, label: [Limit]),
)
```


## Good to know

- A `figure` keeps its caption after its body, so a `pause` in the body hides the caption until the body is complete. To show the caption from the first subslide, start it with `#meanwhile`: `#figure(caption: [#meanwhile ..])[ #lilaq-diagram(..) ]`.
