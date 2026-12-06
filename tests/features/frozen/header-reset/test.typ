// A footnote in the header of every page has to be the same number on every
// subslide, and with `reset-footnote-number-per-slide`, which is on by default,
// the first one of its slide: the footnote counter restarts before the header of
// the first page of a slide, so a header with a footnote shows 1 on all of them,
// and the body of the slide behind it starts from 1. A slide that turns the reset
// off continues from the slide before it. A slide that runs onto a second page
// keeps counting there, as the header of that page makes another footnote, which
// is what plain Typst gives too.
//
// Every slide writes the counter down where its body starts, which is behind
// the header, and some of them again behind their own footnotes. The slide that
// runs over several pages writes down the page as well, and the footnotes that
// it counts behind its own footnote are worked out from the pages that the
// document gave it. The test runs under promoted warnings, as touying warns when a
// slide ends with another value than its dry run has.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  header: [Head#footnote[in the header]],
)
#set text(size: 8pt)

#let record-start(slide) = context build-record(
  slide,
  counter(footnote).get().first(),
  group: "start",
)
#let record-end(slide) = context build-record(
  slide,
  counter(footnote).get().first(),
  group: "end",
)
// The footnotes and the page, for the slide that runs over several pages.
#let record-page(slide, group) = context [#metadata((
  slide: slide,
  value: (counter(footnote).get().first(), here().page()),
  group: group,
))<frozen-record>]

// A footnote of its own and two subslides after the header.
#slide[
  #record-start(0)
  A#footnote[x] #pause B #pause C
  #record-end(0)
]

#slide[
  #record-start(1)
  Static
]

#slide[
  #record-start(2)
  A#footnote[y]#footnote[z] #pause B
  #record-end(2)
]

// The slide that turns the reset off continues from the slide before it, which
// ended with its header, `y` and `z`.
#slide(config: config-common(reset-footnote-number-per-slide: false))[
  #record-start(3)
  A#footnote[w] #pause B
  #record-end(3)
]

#slide[
  #record-start(4)
  A #pause B
]

// A body that runs over several pages in every subslide.
#slide[
  #record-page(5, "start-page")
  A#footnote[v]
  #for line in range(60) [Line #line \ ]
  #record-page(5, "end-page")
  #pause
  B
]

#slide[
  #record-start(6)
  Last
]

// What the footnote counter holds where the body of a slide starts, and where
// it ends for the slides that have a footnote.
#let subslides = (3, 1, 2, 2, 2, 2, 1)
#check-records(
  slide => (1, 1, 1, 4, 1, 1, 1).at(slide),
  subslides
    .enumerate()
    .filter(((slide, _)) => slide != 5)
    .map(((_, count)) => count),
  group: "start",
)
#check-records(
  slide => (2, none, 3, 5).at(slide),
  (3, 2, 2),
  group: "end",
)

// The slide on several pages: in every subslide the header has restarted the
// counter to 1, and every page behind the first one has made another footnote in
// its header, behind the one of the body.
#context {
  let starts = query(<frozen-record>).filter(record => (
    record.value.group == "start-page"
  ))
  let ends = query(<frozen-record>).filter(record => (
    record.value.group == "end-page"
  ))
  assert.eq(starts.len(), 2, message: "one record for every subslide")
  assert.eq(ends.len(), 2, message: "one record for every subslide")
  for (start, end) in starts.zip(ends) {
    let (start-footnotes, start-page) = start.value.value
    let (end-footnotes, end-page) = end.value.value
    assert.eq(start-footnotes, 1, message: "the header of the slide")
    assert(
      end-page - start-page >= 1,
      message: "the body runs onto a second page",
    )
    assert.eq(
      end-footnotes,
      start-footnotes + 1 + (end-page - start-page),
      message: "the footnote of the body and the header of every later page",
    )
  }
}
