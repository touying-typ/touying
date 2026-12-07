---
sidebar_position: 7
---

# Fletcher

[Fletcher](https://github.com/Jollywatt/typst-fletcher) 通过节点和边绘制图表。用 `touying-reduce` 把它的 `diagram` 绑定一次，你就可以在节点和边之间放入 `pause`、`meanwhile`、`only` 和 `uncover`，或以其他任何方式自由地为它们添加动画。

```typst
#let fletcher-diagram = touying-reduce.with(fletcher) // touying-diagram.with(fletcher) // 也可以，两者同义
```

## 用 `pause` 逐步显示

Fletcher 把节点和边作为参数，因此你可以直接在它们之间写 `pause`，也可以照常传入 `spacing` 等其他命名参数：

```example
#import "@preview/touying:0.8.1": *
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

## 使用 slide 的 `self`

使用 callback-style 的 slide 时，你也可以使用 utils 中的 `uncover`、`only` 和 `alternatives`，并用 CeTZ 的 `hide` 进行遮盖，Fletcher 0.6 基于 CeTZ 构建，并将其公开为 `fletcher.cetz`。你必须自己计算子幻灯片的数量，并传入正确的 `repeat`：

```example
#import "@preview/touying:0.8.1": *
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

