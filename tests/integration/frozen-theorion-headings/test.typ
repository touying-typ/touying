// A Theorion counter that takes levels from the headings works its numbers out
// from the headings before it. The dry run behind the frozen counters therefore
// keeps a copy of every heading, with its title, which it never shows, and out
// of every outline, and numbers it as the document did where the slide is: a
// section whose numbering a set rule switched off has no number in the dry run
// either, though the end of the document, where the dry run is laid out, numbers
// its headings again.
//
// The deck has a numbered section with an animated slide, an unnumbered section
// with a slide, a second numbered section with an animated slide, and a slide
// under a heading of its own. Every slide writes down the counter where it starts,
// which is only right when the headings in the dry run were numbered as they were
// in the document. The copies must not show up in an outline either. The test
// runs under promoted warnings, as touying warns when a slide ends with another
// value than its dry run has.
//
// The slide Third ends with an outline of the figures, whose title heading
// restarts the theorem counter of the section and is not in the content of the
// slide.
//
// The title of the slide Second holds a figure and a block equation. A copy of
// the heading has to leave them out, or the dry run counts them a second time and
// the slide ends with another figure and equation number than its dry run, which
// touying warns about. The deck needs all five layout passes, so it cannot also
// write down the two counters, as its records would lag one pass behind.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import "../../features/frozen/common.typ": *
#import cosmos.clouds: *

#show: show-theorion
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (theorem-counter,)),
)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)")
#set-inherited-levels(1)
#set text(size: 8pt)

#let records(slide) = context build-record(
  slide,
  (theorem-counter.get)(),
)

= One

#slide[
  == First
  #records(0)
  #theorem[A] #pause #theorem[B]
]

#set heading(numbering: none)

= Unnumbered

== Unnumbered slide
#records(1)
#theorem[A] #pause #theorem[B]

#set heading(numbering: "1.1")

= Two

#slide[
  == Second #figure(rect(), caption: [In the title]) $ y $
  #records(2)
  #theorem[A] #pause #theorem[B]
]

== Third
#records(3)
#theorem[A] #pause #theorem[B]
#outline(target: figure)

// The headings of the outline that the deck has: three sections, the titles of
// the two slides that are written out, which are laid out on both subslides, and
// the titles of the other two, which are not.
#context {
  let titles = query(heading.where(outlined: true))
  assert.eq(titles.len(), 3 + 2 * 2 + 2)
}

// Where each slide starts: the section, and the theorems the section has had.
#check-records(
  slide => ((1, 0), (1, 0), (2, 0), (2, 2)).at(slide),
  (2,) * 4,
)
