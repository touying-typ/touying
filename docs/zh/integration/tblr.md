---
sidebar_position: 17
---

# Tblr

[tblr](https://github.com/PgBiel/typst-tblr) 提供 LaTeX tabularray 风格的表格。

若要逐行显示表格，请为 `tblr` 创建一个 reducer。把各个单元格作为参数传入，并在值之间放上 `pause`。尚未显示的值会被隐藏，并像普通表格那样保留其空间。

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
