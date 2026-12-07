---
sidebar_position: 17
---

# Tblr

[tblr](https://github.com/PgBiel/typst-tblr) makes tables in the style of LaTeX's tabularray.

To show the table row by row, make a reducer for `tblr`. You pass the cells as arguments, and put `pause` between the values. Values that are not shown yet are hidden and keep their room, just like in a normal table.

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/tblr:0.5.0": tblr, rows

#let tblr-tblr = touying-reducer.with(reduce: tblr, cover: hide)

#show: simple-theme.with(aspect-ratio: "16-9")

== Scores

#tblr-tblr(
  columns: 3,
  caption: [Results],
  rows(0, fill: gray.lighten(70%)),
  [Name], [Score], [Rank],
  pause,
  [Alice], [92], [1],
  pause,
  [Bob], [85], [2],
  pause,
  [Carol], [77], [3],
)
```

A reducer is needed because `tblr` reads all its cells at once, so a `pause` between them is not seen. Nothing has to be frozen. The caption of the table is a figure, and touying freezes the numbers of table figures by itself, so the table is Table 1 on every subslide. The options of `tblr`, like `columns`, go into the call.
