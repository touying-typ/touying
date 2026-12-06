// `outline-only-on-last-subslide` in a handout: of the pages it shows for a
// slide, all but the last are copies. This is a test of its own, as
// `handout: true` is set for the whole deck and cannot share the file of
// `outline-last-subslide`.
//
// Compile-only: the elements an outline selects are read back from the
// document, recorded by a `show outline` rule outside of the slides.

#import "/lib.typ": *
#import themes.simple: *

#show: simple-theme.with(config-common(
  new-section-slide-fn: none,
  handout: true,
  outline-only-on-last-subslide: true,
))

#show outline: it => {
  [#metadata(it.target)<outline-target>]
  it
}

#let figure-of(name) = figure(
  rect(width: 1cm, height: 1cm),
  caption: name,
)
#let copies(name) = (
  query(figure).filter(it => it.caption.body.text == name).len()
)
#let entries(name) = (
  query(<outline-target>)
    .map(it => query(it.value))
    .flatten()
    .filter(it => it.caption.body.text == name)
    .len()
)

== Two pages of three steps

#slide(config: config-common(handout-subslides: (1, 2)))[
  #figure-of("A")
  #pause
  #figure-of("B")
  #pause
  #figure-of("C")
]

== One page of three steps

#figure-of("D")

#pause

#figure-of("E")

#pause

Last step.

== Outline

#outline(target: figure)

#context {
  // Every shown page makes the figures it holds, the last one is listed.
  for name in ("A", "B") {
    assert.eq(copies(name), 2, message: name + " copies")
    assert.eq(entries(name), 1, message: name + " entries")
  }
  // A covered figure still exists, on the pages that show the slide.
  assert.eq(copies("C"), 2)
  assert.eq(entries("C"), 1)
  for name in ("D", "E") {
    assert.eq(copies(name), 1, message: name + " copies")
    assert.eq(entries(name), 1, message: name + " entries")
  }
}
