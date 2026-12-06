// What the freezing has to get right in the layouts that are laid out another
// way: `breakable: false`, which measures the body of every page, and a notes
// panel, which lays a note out beside the slide. Both need every layout pass they
// get, and the deck has to settle with the dry run in it.
//
// One deck: a figure on an animated slide whose note has a numbered equation, an
// animated slide with an announcement and no equation of its own, and a slide
// whose list items change a counter around a pause. The changes that stand between
// the items of a list are moved behind it by Typst, so the slide ends with the
// value of the change in the middle. The last slide reads everything where its
// body starts. The test runs under promoted warnings.

#import "/lib.typ": *
#import themes.simple: *

#let c = counter("c")

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    breakable: false,
    show-notes-on-second-screen: right,
    frozen-counters: (c,),
  ),
)

#slide[
  #figure(rect(width: 2cm, height: 1cm), caption: [A])
  #speaker-note[A note with an equation $ q $]
  #pause
  Second
]

#slide[
  #touying-notify-contextual-update(() => none)
  First
  #pause
  Second
]

#slide[
  - #c.update(1)
  #c.update(7)
  #pause
  - #c.step()
  - #c.update(4)
]

#slide[
  #context {
    // The equation of the note is not one of the slides.
    assert.eq(counter(math.equation).get(), (0,))
    assert.eq(counter(figure.where(kind: image)).get(), (1,))
    assert.eq(c.get(), (7,))
  }
  #pause
  Last
]
