// A number counts the subslides of the content itself. Content that has no label for the
// subslide asked for is an error, and the steps of the content itself are
// counted with `base`.
#import "/lib.typ": *
#import themes.simple: *
#import "@preview/cetz:0.5.3"
#show: simple-theme.with(aspect-ratio: "16-9")
#let cetz-canvas = touying-reducer.with(
  reduce: cetz.canvas,
  cover: cetz.draw.hide.with(bounds: true),
)
#slide[
  #cetz-canvas(label: "diagram", {
    import cetz.draw: *
    rect((0, 0), (4, 3))
    (pause,)
    circle((2, 1.5), radius: 0.8)
  })
]
#slide[#touying-recall(<diagram>, subslides: 9)]
