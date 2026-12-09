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

之所以需要 reducer，是因为 `tblr` 一次性读取其所有单元格，看不到它们之间的 `pause`。无需冻结任何东西。表格的标题是一个 figure，而 touying 会自动冻结表格 figure 的编号，因此该表格在每个子幻灯片上都是 Table 1。`tblr` 的选项（如 `columns`）写在调用中。
