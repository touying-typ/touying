// Typst lays the header, the page preamble and the footer out on every page of a
// subslide that runs over several pages, so a change that one of them makes
// counts once for each of them. For the last subslide of a slide the dry run
// replays them as many times as the document has pages for it, and the next slide
// starts from the result. The first page alone does not make up for a page that
// only holds what spills over from the body, like a footnote.
//
// Every page steps a counter in its footer, another in its page preamble, and
// numbers an equation in its footer. A slide that runs over several pages runs
// over them in its last subslide, with a normal slide after it that reads all
// three. The pages that a slide has are taken from the pages of the document, not
// from touying: its last subslide begins on the page that its marker is on, and
// the next slide on the page of the marker that it leaves. The
// last slide runs over several pages too. Nothing follows it, so it only has to
// be free of the warning that touying gives when a slide ends with another value
// than its dry run has, and the test runs under promoted warnings.

#import "/lib.typ": *
#import themes.simple: *

#let footers = counter("footers")
#let preambles = counter("preambles")

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  footer: [Footer #footers.step() $ f $],
  config-common(
    frozen-counters: (footers, preambles),
    page-preamble: preambles.step(),
  ),
)

/// The physical page that a slide begins on, and that its last subslide begins
/// on, left at the start of its first subslide and at the start of its last one.
#let mark-slide = only(1, context [#metadata(
  here().page(),
)<first-page>])
#let mark-last(subslide) = only(subslide, context [#metadata(
  here().page(),
)<last-page>])

/// The pages that the last subslide of the slide `slide` runs over, up to the
/// first page of the slide after it.
#let count-pages(slide) = (
  query(<first-page>).at(slide + 1).value - query(<last-page>).at(slide).value
)

/// Asserts what the slide `slide` starts from: for each of the slides before, the
/// pages of its last subslide, and the page preamble of this slide itself.
#let check(slide) = context {
  let pages = range(slide).map(count-pages).sum()
  assert.eq(footers.get(), (pages,), message: "footers on slide " + str(slide))
  assert.eq(
    preambles.get(),
    (pages + 1,),
    message: "preambles on slide " + str(slide),
  )
  assert.eq(
    counter(math.equation).get(),
    (pages,),
    message: "equations on slide " + str(slide),
  )
}

// The last subslide runs over several pages.
#slide[
  #mark-slide
  A
  #pause
  #mark-last(2)
  #lorem(150)
]

#slide[
  #mark-slide
  #check(1)
  #pause
  #check(1)
  #mark-last(2)
]

// The body ends on the first page, and a footnote that is longer than the page
// spills over to a page of its own.
#slide[
  #mark-slide
  B
  #pause
  #mark-last(2)
  Short body #footnote(lorem(600))
]

#slide[
  #mark-slide
  #check(3)
  #pause
  #check(3)
  #mark-last(2)
]

// A slide of one subslide, where the first subslide is the last.
#slide[
  #mark-slide
  #mark-last(1)
  #lorem(150)
]

#slide[
  #mark-slide
  #check(5)
  #pause
  #check(5)
  #mark-last(2)
]

#slide[
  #mark-slide
  #check(6)
  #context {
    assert.eq(query(<first-page>).len(), 7)
    assert.eq(query(<last-page>).len(), 7)
    for slide in (0, 2, 4) {
      assert(
        count-pages(slide) > 1,
        message: "slide " + str(slide) + " has one page",
      )
    }
  }
  #pause
  #mark-last(2)
  #lorem(150)
]
