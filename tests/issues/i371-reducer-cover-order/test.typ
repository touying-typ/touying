#import "/lib.typ": *
#import themes.simple: *
#import "@preview/cetz:0.5.0"
#import "@preview/fletcher:0.6.0" as fletcher: edge, node

// cetz and fletcher bindings for touying
#let cetz-canvas = touying-reduce.with(cetz)
#let fletcher-diagram = touying-reduce.with(fletcher)

#show: simple-theme

== Fletcher

There is a #pause in this slide.

#let mynode(pos, name) = node(
  pos,
  "",
  shape: "circle",
  stroke: black,
  name: name,
)

// An edge refers to a node by its name, also when the node is covered on this
// subslide or comes later in the diagram. Fletcher 0.6 takes its elements as
// arguments, or as arrays in a code block. A name belongs to one diagram on a
// page, so the code block form has a slide of its own.
#fletcher-diagram(
  mynode((0, 0), <anchor1>),
  uncover(2, mynode((1, 0), <anchor2>)),
  uncover(3, edge(<anchor1>, <anchor2>, "->")),
  edge(<anchor2>, <anchor1>, "--"),
)

== Fletcher in a code block

There is a #pause in this slide.

#meanwhile
#fletcher-diagram({
  mynode((0, 0), <anchor1>)
  (uncover(2, mynode((1, 0), <anchor2>)),)

  (uncover(3, edge(<anchor1>, <anchor2>, "->")),)
  edge(<anchor2>, <anchor1>, "--")
})

== Cetz

There is a #pause in this slide.

// "b" is defined without uncover — on subslide 1 it goes to hidden-parts.
// The line referencing "b.east" is in an uncover fn-wrapper, so it gets
// added to result in-place (before hidden-parts are flushed at the end).
// Previously this broke ordering: CeTZ saw the line before the "b" anchor.
#cetz-canvas(
  {
    import cetz.draw: *

    circle((0, 0), radius: 0.3, name: "a")

    (pause,)

    // not wrapped in uncover — hidden via hidden-parts on subslide 1
    circle((2, 0), radius: 0.3, name: "b")

    // fn-wrapper: processed in-place; references "b" as anchor
    (uncover(3, line("b.east", (3.5, 0))),)
  },
  length: 30pt,
)

== Plain Content

#show: touying-set-config.with(config-methods(
  cover: utils.color-changing-cover,
))

There is a #pause in this slide.

// Same bug, no reducer involved: plain text hidden via hidden-parts on
// subslide 1, followed by an uncover fn-wrapper. The fn-wrapper always
// renders in-place - without flushing hidden-parts first, its content used
// to jump ahead of the still-covered text before it.
Hidden text#uncover("1-")[ Always visible.]
