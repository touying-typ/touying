---
sidebar_position: 17
---

# Tblr

[tblr](https://github.com/PgBiel/typst-tblr) は、LaTeXのtabularrayのスタイルで表を作成します。

表を行ごとに表示するには、`tblr` のreducerを作ります。セルを引数として渡し、値の間に `pause` を置きます。まだ表示されていない値は隠されますが、通常の表と同じように、その領域は確保されたままです。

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

`tblr` はすべてのセルを一度に読み取るため、その間にある `pause` は認識されず、reducerが必要です。固定するものは何もありません。表のキャプションは図であり、Touyingは表の図の番号を自動的に固定するため、表はすべてのサブスライドでTable 1になります。`columns` のような `tblr` のオプションは、呼び出しに渡します。
