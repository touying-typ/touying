---
sidebar_position: 3
---

# CeTZ

[CeTZ](https://github.com/cetz-package/cetz) は描画コマンドから図を作成します。`touying-reduce` でキャンバスを一度バインドすれば、`pause`、`meanwhile`、`uncover` などのすべてのアニメーション関数でアニメーション化できます。

```typst
#let cetz-canvas = touying-reduce.with(cetz)
```

`touying-diagram` は同じ関数の別名です。バインディングを自分で指定したい場合は `touying-reducer` を使用してください。[自作パッケージを連携させる](./reducer-bindings.md)を参照してください。

## `pause` で段階的に表示する

コマンドを波括弧で囲みます。`pause` は配列 `(pause,)` に入れて、描画コマンドの配列と連結できるようにします。

```example
#import "@preview/touying:0.8.1": *
#import themes.metropolis: *
#import "@preview/cetz:0.5.3"

#let cetz-canvas = touying-reduce.with(cetz)

#show: metropolis-theme.with(aspect-ratio: "16-9")

#slide[
  Cetz in Touying:

  #cetz-canvas({
    import cetz.draw: *

    rect((0,0), (5,5))

    (pause,)

    rect((0,0), (1,1))
    rect((1,1), (2,2))
    rect((2,2), (3,3))

    (pause,)

    line((0,0), (2.5, 2.5), name: "line")
  })
]
```

## `only` と `uncover`

`only` と `uncover` も同じように使えます。これらも配列 `(only(..),)` で囲んでください。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#show: simple-theme.with(aspect-ratio: "16-9")
#import "@preview/cetz:0.5.3"

#let cetz-canvas = touying-diagram.with(cetz)

== Only and Uncover in Cetz

Cetz in Touying in subslide #touying-get-config("subslide")

#cetz-canvas({
  import cetz.draw: *

  rect((0,0), (5,5))

  (uncover("2-3", {
    rect((0,0), (1,1))
    rect((1,1), (2,2))
    rect((2,2), (3,3))
  }),)

  (only(3, line((0,0), (2.5, 2.5), name: "line")),)
})
```

## スライドの `self` を使う

utilsのアニメーション関数を使うこともできます。その場合は配列で囲む必要はありませんが、サブスライドを自分で数え、スライド呼び出しに正しい `repeat` を渡す必要があります。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#show: simple-theme.with(aspect-ratio: "16-9")
#import "@preview/cetz:0.5.3"

#slide(repeat: 3, self => [
  #let (uncover, only, alternatives) = utils.methods(self)

  Cetz in Touying in subslide #self.subslide:

  #cetz.canvas({
    import cetz.draw: *
    // カバーにはCeTZのhide関数を使用する
    let uncover = uncover.with(cover-fn: hide.with(bounds: true))

    rect((0,0), (5,5))

    uncover("2-3", {
      rect((0,0), (1,1))
      rect((1,1), (2,2))
      rect((2,2), (3,3))
    })

    only(3, line((0,0), (2.5, 2.5), name: "line"))
  })
])
```

## 知っておくと便利なこと

- キャンバス内のプロットについては[CeTZ Plot](./cetz-plot.md)を参照してください。
