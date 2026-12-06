---
sidebar_position: 4
---

# CeTZ Plot

[cetz-plot](https://github.com/cetz-package/cetz-plot) は、[CeTZ](./cetz.md) のキャンバスの中にプロットや棒グラフなどを描画します。

プロットの系列を1つずつ表示するには、プロットを含むキャンバスを描画するreducerを作ります。`plot.add(..)` の呼び出しは1つの `{..}` ブロックにまとめ、その間に配列 `(pause,)` として `pause` を置きます。まだ表示されていない系列は描画されませんが、軸はすでに最終的な大きさなので、系列が現れても何も動きません。

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#import "@preview/cetz:0.5.3"
#import "@preview/cetz-plot:0.1.4": plot

#let cetz-plot-plot = touying-reducer.with(
  reduce: (..args) => cetz.canvas(plot.plot(..args)),
  cover: item => (
    item.first() + (label: none, plot-stroke: (..) => (), plot-fill: (..) => ()),
  ),
)

#show: simple-theme.with(aspect-ratio: "16-9")

== A Plot

#cetz-plot-plot(size: (8, 5), x-tick-step: 1, y-tick-step: 1, {
  plot.add(((0, 0), (1, 1), (2, 4), (3, 9)), label: [Squares])
  (pause,)
  plot.add(((0, 0), (1, 2), (2, 4), (3, 6)), label: [Doubles], fill: true)
  (pause,)
  plot.add-hline(5)
})
```

カバー関数は、系列とその凡例の項目を描画するものを空にします。`size` のような `plot.plot` のオプションは、呼び出しに渡します。

## 知っておくと便利なこと

- プロット全体や、プロットの隣にあるほかのキャンバスのコマンドを順に表示するだけなら、このreducerは不要です。`touying-reduce.with(cetz)` を使い、[CeTZ](./cetz.md)のページのようにコマンドの間に `(pause,)` を置いてください。このreducerが必要なのは、cetz-plot自体をアニメーション化したい場合だけです。アニメーション化したcetz-plotを、アニメーション化したcetzの図の中に入れ子にすることは、まだサポートされていません。
- 上のカバーは `plot.add`、`plot.add-bar`、`plot.add-hline`、`plot.add-fill-between` に対して使えます。`plot.annotate(..)` はこのカバーでは隠されず、最初から表示されます。
- `figure` はキャプションを本体の後ろに保持するため、本体に `pause` があると、本体が完成するまでキャプションも隠れます。キャプションを早く表示するには、キャプションの先頭に `#meanwhile` を置いて、表示のタイミングを最初のサブスライドに戻します。たとえば `#figure(caption: [#meanwhile ..])[ #cetz-plot-plot(..) ]` のようにします。
