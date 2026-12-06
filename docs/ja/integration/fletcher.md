---
sidebar_position: 7
---

# Fletcher

[Fletcher](https://github.com/Jollywatt/typst-fletcher) はノードとエッジから図を作成します。`touying-reduce` で `diagram` を一度バインドすれば、ノードとエッジの間に `pause`、`meanwhile`、`only`、`uncover` を置いたり、そのほかの方法で自由にアニメーション化したりできます。

```typst
#let fletcher-diagram = touying-reduce.with(fletcher) // touying-diagram.with(fletcher) // でも同じ。両者は同義
```

## `pause` で段階的に表示する

Fletcherはノードとエッジを引数として受け取るので、`pause` はそれらの間にそのまま書けます。`spacing` などのほかの名前付き引数も通常どおり渡せます。

```example
#import "@preview/touying:0.8.0": *
#import themes.metropolis: *
#import "@preview/fletcher:0.6.0" as fletcher: node, edge

#let fletcher-diagram = touying-reduce.with(fletcher)

#show: metropolis-theme.with(aspect-ratio: "16-9")

== Fletcher in Touying:

#fletcher-diagram(
  node-stroke: .1em,
  node-fill: gradient.radial(blue.lighten(80%), blue, center: (30%, 20%), radius: 80%),
  spacing: 4em,
  edge((-1,0), "r", "-|>", `open(path)`, label-pos: 0, label-side: center),
  node((0,0), `reading`, radius: 2em),
  edge((0, 0), `read()`, "--|>", loop: top, size: 3em),
  pause,
  edge(`read()`, "-|>"),
  node((1,0), `eof`, radius: 2em),
  pause,
  edge(`close()`, "-|>"),
  node((2,0), `closed`, radius: 2em, extrude: (-2.5, 0)),
  edge((0,0), (2,0), `close()`, "-|>", bend: -40deg),
)
```

## スライドの `self` を使う

コールバック形式のスライドでは、utilsの `uncover`、`only`、`alternatives` を使い、カバーにはCeTZの `hide` を使うこともできます。Fletcher 0.6はCeTZの上に作られており、それを `fletcher.cetz` として公開しています。サブスライドは自分で数え、正しい `repeat` を渡す必要があります。

```example
#import "@preview/touying:0.8.0": *
#show: themes.simple.simple-theme.with(aspect-ratio: "16-9")
#import "@preview/fletcher:0.6.0" as fletcher: diagram, edge, node

#let diagram = touying-diagram.with(fletcher)

#slide(repeat: 6, self => {
  let (uncover, only, alternatives) = utils.methods(self)
  let uncover = uncover.with(cover-fn: fletcher.cetz.draw.hide.with(bounds: true))
  diagram(
    node((0, 0), name: <A>)[$A$],
    pause,
    edge("->"),
    node((1, 0), name: <B>)[$B$],
    pause,
    edge("->"),
    node((2, 0), name: <C>)[$C$],
    uncover("4,6", edge(<A>, "~", <B>, bend: 40deg, stroke: red)),
    only("5,6", edge(<B>, "~", <C>, bend: 40deg, stroke: green)),
    only("6", edge(<C>, "~", <A>, bend: 40deg, stroke: blue)),
  )
})
```
