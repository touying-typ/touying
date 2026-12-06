// A Theorion counter that takes its levels from the headings must give the same
// numbers on every subslide, also when a section has no number and when the title
// of a slide holds a numbered figure and a block equation, which must be counted
// once for each place the title is drawn, not once for every subslide and not for
// the copy of the title that the dry run makes. Every slide prints the equation
// and figure counters where its body starts, behind its own title.
//
// The checks are the asserts, which compare the theorem counter where every slide
// starts with the numbers of plain Typst (a counter that restarts at every
// heading of level 1, the inherited level, also at one without a number) and count
// the headings of the outline, and touying's warning that a slide ends with
// another value than its dry run has, which the test turns into an error under
// promoted warnings. The printed numbers and the pages are for the owner to
// inspect: the printed counters lag a layout pass, so they cannot be asserted
// here.
//
// Pages 1 and 2, slide "1.1 First", subslide 1 and 2: "equations 0, images 0";
//   "Theorem 1.1 A" on both, and "Theorem 1.2 B" on page 2 only.
// Pages 3 and 4, slide "Unnumbered slide" under the section without number: the
//   theorem counter restarted, "Theorem 1.1 A" on page 3, plus "Theorem 1.2 B" on
//   page 4; "equations 0, images 0".
// Pages 5 and 6, slide "2.1 Second", an explicit slide whose title, with "Figure
//   N: In the title" and the equation y (N), is drawn in the header and in the
//   body, as "Figure 1" and (1) in the header and "Figure 2" and (2) in the body
//   on both pages: "equations 2, images 2", "Theorem 2.1 A" on both and "Theorem
//   2.2 B" on page 6 only.
// Pages 7 and 8, slide "2.2 Third": "equations 2, images 2" (the same as after
//   the title above, nothing is counted twice), "Theorem 2.3 A" on both, and
//   "Theorem 2.4 B" on page 8 only: the theorems of the slide before are counted
//   once, however many subslides it has.
//   Page 8 ends with an outline of the figures, which lists the four figures of
//   the titles of the two pages before, Figure 1 and Figure 2 twice, and no copy
//   of the dry run. The title of the outline is a heading of its own, which does
//   not restart the theorem counter of the slide, and the header of both pages
//   shows it as "Contents".

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import "../../features/frozen/common.typ": *
#import cosmos.clouds: *

#show: show-theorion
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    frozen-counters: (theorem-counter,),
    new-section-slide-fn: none,
  ),
)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)")
#set text(size: 16pt)

// The theorem counter where the slide starts is checked by the test itself, and
// the headings of the dry run must not show up in an outline. The deck needs all
// five layout passes, so it cannot also write down the two counters as records,
// which lag one pass behind, and they are the printed ones.
#let records(slide) = context build-record(slide, (theorem-counter.get)())

#let counts = context [equations #counter(math.equation).get().first(), images #counter(figure.where(kind: image)).get().first()]

#set-inherited-levels(1)

= One

// The title of an explicit slide is in the content of the slide, which the dry run
// keeps a copy of.
#slide[
  == First
  #records(0)
  #counts
  #theorem[A] #pause #theorem[B]
]

#set heading(numbering: none)

= Unnumbered

== Unnumbered slide
#records(1)
#counts
#theorem[A] #pause #theorem[B]

#set heading(numbering: "1.1")

= Two

#slide[
  == Second #figure(rect(width: 1cm, height: 3mm), caption: [In the title]) $ y $
  #records(2)
  #counts
  #theorem[A] #pause #theorem[B]
]

== Third
#records(3)
#counts
#theorem[A] #pause #theorem[B]
#outline(target: figure.where(kind: image))

// The headings of the outline that the deck has: three sections, the titles of
// the two slides that are written out, which are laid out on both subslides, and
// the titles of the other two, which are not. The copies of the dry run are not
// among them.
#context {
  let titles = query(heading.where(outlined: true))
  assert.eq(titles.len(), 3 + 2 * 2 + 2)
}

// Where each slide starts: the section, and the theorems the section has had.
#check-records(
  slide => ((1, 0), (1, 0), (2, 0), (2, 2)).at(slide),
  (2,) * 4,
)
