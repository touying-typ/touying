---
sidebar_position: 12
---

# Lilaq

[Lilaq](https://lilaq.org/) is a plotting package that is built on Typst alone, not on CeTZ.

To show the series of a diagram one by one, make a reducer for `lq.diagram`. You pass the series as arguments, and put `pause` between them. A series that has not come yet is not drawn, but the axes already have their final size, so nothing jumps when it appears:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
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

A reducer is needed because `lq.diagram` reads all its series at once, so a `pause` between them is not seen. The cover function removes what draws a series and its legend entry, and keeps what the axes need. Nothing has to be frozen, because a diagram has no counter. The options of `lq.diagram`, like `width`, go into the call.

## Good to know

- `touying-reduce.with(lq.diagram)` fails with "Unexpected child". `touying-reduce(lq, ..)` fails with "not supported by `touying-reduce()`", because Lilaq does not tell touying how to reduce it. Use the reducer above. The minimal examples are in `local/integration/lilaq/`.
- The cover above was checked with `lq.plot`, `lq.scatter`, `lq.bar`, `lq.stem`, `lq.hlines`, `lq.rect`, `lq.colormesh` and `lq.place`.
- A `figure` keeps its caption after its body, so a `pause` in the body hides the caption until the body is complete. To show the caption from the first subslide, end the body with `#meanwhile`: `#figure(caption: [..])[ #lilaq-diagram(..) #meanwhile ]`.
