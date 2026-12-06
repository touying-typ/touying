// What a header makes is counted once for its slide, however many subslides the
// slide has, also when nothing else on the slide makes anything: the header of
// the first subslide has nothing behind it to show a change, and the rewind of
// the second one has to know that it started from a value the header had
// already moved. The header has a numbered equation, a footnote and both kinds of
// figure, the slides are animated and static ones, and every slide reads the
// items where its body starts, which is after its own header. A slide with a
// numbered equation in its body has the body count too.
//
// The test runs under promoted warnings, as touying warns when a slide ends with
// another value than its dry run has.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  header: [
    Head#footnote[in the header]
    $ h $
    #figure(rect(width: 2mm, height: 2mm), caption: [h])
    #figure(kind: table, rect(width: 2mm, height: 2mm), caption: [t])
  ],
  config-common(reset-footnote-number-per-slide: false),
)
#set text(size: 8pt)

#let record-items(slide) = context {
  build-record(slide, counter(footnote).get().first(), group: "footnote")
  build-record(slide, counter(math.equation).get().first(), group: "equation")
  build-record(
    slide,
    counter(figure.where(kind: image)).get().first(),
    group: "image",
  )
  build-record(
    slide,
    counter(figure.where(kind: table)).get().first(),
    group: "table",
  )
}

// The subslides of every slide, and whether the slide freezes. A slide that
// does not freeze counts its header on every subslide, as plain Typst does.
// Nothing on the slides makes an element, except on the fourth, whose body has
// one equation.
#let slides = (
  (subslides: 3, frozen: true),
  (subslides: 2, frozen: true),
  (subslides: 1, frozen: true),
  (subslides: 3, frozen: true),
  (subslides: 2, frozen: false),
  (subslides: 4, frozen: true),
  (subslides: 3, frozen: false),
  (subslides: 1, frozen: true),
)
#let unfrozen = config-common(enable-frozen-states-and-counters: false)

#slide[
  #record-items(1)
  A #pause B #pause C
]

#slide[
  #record-items(2)
  A #pause B
]

#slide[
  #record-items(3)
  Static
]

#slide[
  #record-items(4)
  A #pause $ q $ #pause C
]

#slide(config: unfrozen)[
  A #pause B
]

#slide[
  #record-items(6)
  A #pause B #pause C #pause D
]

#slide(config: unfrozen)[
  A #pause B #pause C
]

#slide[
  #record-items(8)
  Last
]

// The slides that do not freeze write nothing down, as what they hold differs
// from one subslide to the next, and the slide behind them tells how often they
// counted. The records of a slide come behind its own header, which counts one of each
// as the headers of the slides before, on every subslide of a slide that does not
// freeze. The body of the fourth slide has one more equation, which only the
// slides behind it have counted.
#let get-headers(slide) = {
  let before = slides.slice(0, slide - 1)
  (
    1
      + before
        .map(part => if part.frozen { 1 } else { part.subslides })
        .sum(default: 0)
  )
}
#let get-equations(slide) = get-headers(slide) + int(slide > 4)
#let subslides = slides.filter(part => part.frozen).map(part => part.subslides)
#check-records(get-headers, subslides, group: "footnote")
#check-records(get-equations, subslides, group: "equation")
#check-records(get-headers, subslides, group: "image")
#check-records(get-headers, subslides, group: "table")
