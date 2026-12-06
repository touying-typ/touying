---
sidebar_position: 4
---

# CeTZ

[CeTZ](https://github.com/cetz-package/cetz) draws diagrams from drawing commands. Bind its canvas once with `touying-reduce`, and you can put `pause`, `meanwhile`, `only` and `uncover` between the commands of a canvas:

```typst
#let cetz-canvas = touying-reduce.with(cetz)
```

`touying-diagram` is the same function under another name. If you want to give the bindings yourself, use `touying-reducer`, see [Integrate Your Package](./reducer-bindings.md).

## Reveal with `pause`

Wrap the commands in curly braces. Put `pause` in an array, `(pause,)`, so that it can be joined with the arrays of the drawing commands:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.metropolis: *
#import "@preview/cetz:0.5.2"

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

## `only` and `uncover`

`only` and `uncover` work in the same way. Wrap them in an array too, `(only(..),)`:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme.with(aspect-ratio: "16-9")
#import "@preview/cetz:0.5.2"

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

## With the slide `self`

You can also take the animation functions from the slide `self`. Then you do not wrap them in an array, but you have to count the subslides yourself and pass the right `repeat`:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme.with(aspect-ratio: "16-9")
#import "@preview/cetz:0.5.2"

#slide(repeat: 3, self => [
  #let (uncover, only, alternatives) = utils.methods(self)

  Cetz in Touying in subslide #self.subslide:

  #cetz.canvas({
    import cetz.draw: *
    // use the hide function of cetz for covering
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

## Good to know

- `pause` between commands only works inside a `touying-reduce` canvas. In a plain `cetz.canvas` it fails.
- A hidden part keeps its room because the cover function is the `hide` of CeTZ with `bounds: true`. The canvas does not change its size when a part appears.
- For plots in a canvas, see [CeTZ Plot](./cetz-plot.md).
