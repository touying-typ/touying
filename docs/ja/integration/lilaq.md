---
sidebar_position: 11
---

# Lilaq

[Lilaq](https://lilaq.org/) は、CeTZではなくTypstだけで構築されたプロットパッケージです。

グラフの系列を1つずつ表示するには、`lq.diagram` のreducerを作ります。系列を引数として渡し、その間に `pause` を置きます。まだ表示されていない系列は描画されませんが、軸はすでに最終的な大きさなので、系列が現れても何も動きません。

```example
#import "@preview/touying:0.8.0": *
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

## 知っておくと便利なこと

- `figure` はキャプションを本体の後ろに保持するため、本体に `pause` があると、本体が完成するまでキャプションも隠れます。最初のサブスライドからキャプションを表示するには、`#meanwhile` で始めます。`#figure(caption: [#meanwhile ..])[ #lilaq-diagram(..) ]` のようにします。
