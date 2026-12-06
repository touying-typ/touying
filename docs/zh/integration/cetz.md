---
sidebar_position: 3
---

# CeTZ

[CeTZ](https://github.com/cetz-package/cetz) 通过绘图命令绘制图表。用 `touying-reduce` 把它的画布绑定一次，你就可以用 `pause`、`meanwhile`、`uncover` 以及所有其他动画函数为它添加动画。

```typst
#let cetz-canvas = touying-reduce.with(cetz)
```

`touying-diagram` 是同一个函数的另一个名字。如果你想自己提供绑定，请使用 `touying-reducer`，参见[集成你自己的包](./reducer-bindings.md)。

## 用 `pause` 逐步显示

把命令包在花括号中。把 `pause` 放进数组 `(pause,)`，这样它就能与绘图命令产生的数组连接起来：

```example
#import "@preview/touying:0.8.0": *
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

## `only` 与 `uncover`

`only` 和 `uncover` 的用法相同。同样需要把它们包在数组中，即 `(only(..),)`：

```example
#import "@preview/touying:0.8.0": *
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

## 使用 slide 的 `self`

你也可以从 utils 中取得动画函数。此时无需把它们包在数组中，但你必须自己计算子幻灯片的数量，并把正确的 `repeat` 传给 slide 调用：

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme.with(aspect-ratio: "16-9")
#import "@preview/cetz:0.5.3"

#slide(repeat: 3, self => [
  #let (uncover, only, alternatives) = utils.methods(self)

  Cetz in Touying in subslide #self.subslide:

  #cetz.canvas({
    import cetz.draw: *
    // 使用 cetz 的 hide 函数进行遮盖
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

## 注意事项

- 关于画布中的函数图，请参阅 [CeTZ Plot](./cetz-plot.md)。
