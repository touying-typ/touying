// What the preamble of a slide makes counts under the numbering that is in force
// at the slide, not the one at the end of the document, where the dry run is laid
// out. The preamble has a block equation, a figure of an image and a figure of a
// table, and the numbering of the equations and of the figures is switched
// between the slides, on, off and on again, by set rules and by the `setting` of
// a slide: a figure whose numbering a set rule switches off is not counted, an
// equation that a slide numbers is, and the two do not depend on each other. The
// same deck has footnotes that only refer to another footnote, which make no
// number of their own, however often they are used on the subslides of a slide.
//
// Every slide has two subslides and writes down the counters where it starts, and
// the last one is read after all the others. The numbers are those of a deck that
// has no subslides: what each slide counts once. The test runs under promoted
// warnings, as touying warns when a slide ends with another value than its dry
// run has.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(reset-footnote-number-per-slide: false),
)
#set text(size: 8pt)

#let records(slide) = context {
  build-record(slide, counter(footnote).get().first(), group: "footnote")
  build-record(slide, counter(math.equation).get().first(), group: "equation")
  build-record(
    slide,
    counter(figure.where(kind: table)).get().first(),
    group: "table",
  )
  build-record(
    slide,
    counter(figure.where(kind: image)).get().first(),
    group: "image",
  )
}

// A block equation and two figures in the preamble of the slide, in front of the
// first subslide.
#let preamble = config-common(
  slide-preamble: self => [#figure(table[t]) #figure(rect(
      width: 1mm,
      height: 1mm,
    )) $ p $],
)
#let with-equation-numbers(body) = {
  set math.equation(numbering: "(1)")
  body
}

// What every slide counts once. The preamble comes before the records of its
// slide, the body behind them. The footnotes that refer to another one are not
// in it.
#let counted = (
  // Both numbered.
  (
    preamble: (footnote: 0, equation: 1, table: 1, image: 1),
    body: (footnote: 1, equation: 0, table: 0, image: 0),
  ),
  // No figure numbers, equation numbers by the slide.
  (
    preamble: (footnote: 0, equation: 1, table: 0, image: 0),
    body: (footnote: 2, equation: 0, table: 0, image: 0),
  ),
  // No equation numbers, figure numbers.
  (
    preamble: (footnote: 0, equation: 0, table: 1, image: 1),
    body: (footnote: 1, equation: 0, table: 0, image: 0),
  ),
  (
    preamble: (footnote: 0, equation: 0, table: 0, image: 0),
    body: (footnote: 0, equation: 0, table: 0, image: 0),
  ),
)
#let get-count(item, slide) = {
  let before = counted.slice(0, slide)
  let sum = before
    .map(part => part.preamble.at(item) + part.body.at(item))
    .sum(default: 0)
  sum + counted.at(slide).preamble.at(item)
}

#set math.equation(numbering: "(1)")
#set figure(numbering: "1")

#slide(config: preamble)[
  #records(0)
  Start #footnote[First]<first> #pause End
]

// A set rule between the slides switches both numberings off. The slide numbers
// its equations by itself, with `setting`.
#set math.equation(numbering: none)
#set figure(numbering: none)

#slide(config: preamble, setting: with-equation-numbers)[
  #records(1)
  A#footnote[Second]<second> #pause B#footnote(<second>)
  #footnote[Third]
]

// The figures are numbered again, the equations are not.
#set figure(numbering: "1")

#slide(config: preamble)[
  #records(2)
  A#footnote(<first>)#footnote[Fourth] #pause #footnote(<first>)
  #footnote(<second>)
]

// The end of the document, where the dry run is laid out, has the other numbers
// than the slide before it.
#set math.equation(numbering: "(1)")
#set figure(numbering: none)

#slide[
  #records(3)
  Last #pause End
  #for item in ("footnote", "equation", "table", "image") {
    check-records(slide => get-count(item, slide), (2,) * 4, group: item)
  }
]
