// A speaker note is no part of its slide, and the panel that shows it on the
// page must not number the slides: a heading, a figure and a footnote in a note,
// which the panel lays out beside every subslide, count for none of the items of
// the deck. The heading of a note has no number. The notes of three slides have
// all three, and every slide writes down the headings, the figures and the
// footnotes where it starts, with the heading of the slide in front of it. The
// note heading is of level 4, below the level of the slide headings, which a
// heading of level 2 would reset at the next slide, so the last slide has no
// heading of its own: it starts from the levels that the headings of the slides
// before it left, and a counted note heading would show there as a fourth
// level.
//
// The test runs under promoted warnings, as touying warns when a slide ends with
// another value than its dry run has.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    show-notes-on-second-screen: right,
    reset-footnote-number-per-slide: false,
  ),
)

#let records(slide) = context {
  build-record(slide, counter(heading).get(), group: "heading")
  build-record(
    slide,
    counter(figure.where(kind: image)).get().first(),
    group: "figure",
  )
  build-record(slide, counter(footnote).get().first(), group: "footnote")
}
#let note-with-parts(slide) = speaker-note[
  Note #slide
  #heading(level: 4, outlined: false)[In the note]
  #figure(rect(width: 1mm, height: 1mm), caption: [In the note])
  #footnote[In the note]
]

= Top

#slide[
  == First
  #records(0)
  #note-with-parts(0)
  A #pause B
]

#slide[
  == Second
  #records(1)
  #note-with-parts(1)
  A #pause B #pause C
]

#slide[
  == Third
  #records(2)
  #note-with-parts(2)
  A #pause B
]

// No heading of its own: the levels are those that the slide before it left.
#slide[
  #records(3)
  A #pause B
]

// The headings of the slides, one for every slide but the last, which has the
// headings of the one before it and nothing deeper.
#let subslides = (2, 3, 2, 2)
#check-records(
  slide => (1, calc.min(slide, 2) + 1),
  subslides,
  group: "heading",
)
#check-records(slide => 0, subslides, group: "figure")
#check-records(slide => 0, subslides, group: "footnote")
