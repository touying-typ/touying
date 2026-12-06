---
sidebar_position: 8
---

# Fletcher

[Fletcher](https://github.com/Jollywatt/typst-fletcher) draws diagrams from nodes and edges. Bind its `diagram` once with `touying-reduce`, and you can put `pause`, `meanwhile`, `only` and `uncover` between the nodes and edges:

```typst
#let fletcher-diagram = touying-reduce.with(fletcher)
```

`touying-diagram` is the same function under another name.

## Reveal with `pause`

Fletcher takes its nodes and edges as arguments, so you write `pause` between them as it is, and you can pass other named arguments like `spacing` as usual:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.metropolis: *
#import "@preview/fletcher:0.5.8" as fletcher: node, edge

#let fletcher-diagram = touying-reduce.with(fletcher)

#show: metropolis-theme.with(aspect-ratio: "16-9")

#slide[
  Fletcher in Touying:

  #fletcher-diagram(
    node-stroke: .1em,
    node-fill: gradient.radial(blue.lighten(80%), blue, center: (30%, 20%), radius: 80%),
    spacing: 4em,
    edge((-1,0), "r", "-|>", `open(path)`, label-pos: 0, label-side: center),
    node((0,0), `reading`, radius: 2em),
    edge((0,0), (0,0), `read()`, "--|>", bend: 130deg),
    pause,
    edge(`read()`, "-|>"),
    node((1,0), `eof`, radius: 2em),
    pause,
    edge(`close()`, "-|>"),
    node((2,0), `closed`, radius: 2em, extrude: (-2.5, 0)),
    edge((0,0), (2,0), `close()`, "-|>", bend: -40deg),
  )
]
```

## With the slide `self`

You can also take `uncover`, `only` and `alternatives` from the slide `self`, and use the `hide` of Fletcher for covering. You have to count the subslides yourself and pass the right `repeat`:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #show: themes.simple.simple-theme.with(aspect-ratio: "16-9")
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node

#let diagram = touying-diagram.with(fletcher)

#slide(repeat: 6, self => {
  let (uncover, only, alternatives) = utils.methods(self)
  let uncover = uncover.with(cover-fn: fletcher.hide)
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

The same is possible without the `self` style since version 0.7.0.

## Good to know

- `pause` between nodes and edges only works inside a `touying-reduce` diagram. In a plain `fletcher.diagram` it fails.
- A hidden part keeps its room, because the cover function is the `hide` of Fletcher. The diagram does not change its size when a part appears.
