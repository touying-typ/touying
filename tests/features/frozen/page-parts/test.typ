// What the header, the footer and the preambles of a page make counts once for
// its slide, however many subslides the slide has, and once for each of the
// pages that the last subslide runs over, as Typst lays them out on every one of
// them. The header has a footnote, a numbered equation and both kinds of figure,
// the footer a step of a counter, a numbered equation and a footnote, the page
// preamble a step of another counter and the preamble of a slide a footnote.
//
// The slides differ in how they are laid out: a footnote in the body that runs
// over to a page of its own, a body that runs over several pages in its last
// subslide or in its only one, a slide without a header, a slide that does not
// freeze, which counts them on every subslide as plain Typst does, a slide with
// three subslides, and `reset-footnote-number-per-slide`, on by default, which
// restarts the footnote counter before the header of the slide. Every slide that
// freezes writes down every item where its body starts, behind the page preamble
// and the header of its first page, and the expected values are the numbers of
// plain Typst. The last slide runs over several pages too, and nothing follows
// it, so it only has to be free of touying's warning that a slide ends with
// another value than its dry run has. The test runs under promoted warnings.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#let footers = counter("footers")
#let preambles = counter("preambles")

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  header: [
    Head#footnote[in the header]
    $ h $
    #figure(rect(width: 2mm, height: 2mm), caption: [h])
    #figure(kind: table, rect(width: 2mm, height: 2mm), caption: [t])
  ],
  footer: [Foot #footers.step() $ f $#footnote[in the footer]],
  config-common(
    frozen-counters: (footers, preambles),
    page-preamble: preambles.step(),
  ),
)
#set text(size: 8pt)
// So that a long footnote does not fit on the page of its body.
#show footnote.entry: set text(size: 20pt)

/// The physical page that a slide begins on, and that its last subslide begins
/// on, left at the start of its first subslide and at the start of its last one.
#let mark-slide = only(1, context [#metadata(
  here().page(),
)<first-page>])
#let mark-last(subslide) = only(subslide, context [#metadata(
  here().page(),
)<last-page>])

#let record-start(slide) = context build-record(slide, (
  footnote: counter(footnote).get().first(),
  equation: counter(math.equation).get().first(),
  image: counter(figure.where(kind: image)).get().first(),
  table: counter(figure.where(kind: table)).get().first(),
  footers: footers.get().first(),
  preambles: preambles.get().first(),
))

// More than a page of text.
#let lines = for line in range(60) [Line #line \ ]

#let reset-off = config-common(reset-footnote-number-per-slide: false)
#let preamble-footnote = config-common(
  slide-preamble: self => if self.subslide == 1 [Pre#footnote[in the preamble]],
)
#let unfrozen = config-common(enable-frozen-states-and-counters: false)

// How every slide counts besides its header and its footer: the equations and
// footnotes of its body and the footnotes of its slide preamble, and whether it
// freezes and restarts the footnotes.
#let slides = (
  (
    frozen: true,
    header: true,
    reset: true,
    equations: 0,
    footnotes: 1,
    preamble: 1,
  ),
  (
    frozen: true,
    header: true,
    reset: false,
    equations: 1,
    footnotes: 0,
    preamble: 0,
  ),
  (
    frozen: false,
    header: true,
    reset: false,
    equations: 0,
    footnotes: 0,
    preamble: 0,
  ),
  (
    frozen: true,
    header: true,
    reset: false,
    equations: 0,
    footnotes: 1,
    preamble: 1,
  ),
  (
    frozen: true,
    header: false,
    reset: true,
    equations: 0,
    footnotes: 0,
    preamble: 0,
  ),
  (
    frozen: true,
    header: true,
    reset: false,
    equations: 0,
    footnotes: 0,
    preamble: 0,
  ),
)

// The last of three subslides runs over several pages, so the later subslides
// rewind from the one before, which is not the first. The footnote of the
// preamble is on the first subslide only, behind the reset of the footnotes that
// a slide starts with.
#slide(config: preamble-footnote)[
  #mark-slide
  #record-start(0)
  A#footnote[in the body]
  #pause
  B
  #pause
  #mark-last(3)
  #only(3, lines)
]

// A static slide with a numbered equation of its own, behind a reset.
#slide(config: reset-off)[
  #mark-slide
  #record-start(1)
  $ q $
  #mark-last(1)
]

// A slide that does not freeze, behind and in front of slides that do.
#slide(config: reset-off + unfrozen)[
  #mark-slide
  A
  #pause
  #mark-last(2)
  B
]

// The body ends on the first page, and a footnote that is longer than the page
// spills over to a page of its own, behind a footnote of the preamble again.
#slide(config: reset-off + preamble-footnote)[
  #mark-slide
  #record-start(3)
  C
  #pause
  #mark-last(2)
  Short body #footnote(lorem(300))
]

// A slide of one subslide, where the first subslide is the last, behind a reset,
// and with no header, which then counts nothing.
#slide(config: config-store(header: none))[
  #mark-slide
  #record-start(4)
  #mark-last(1)
  #lines
]

/// The pages that a slide counts its header, footer and preambles on: those of
/// its last subslide if it freezes, all of its pages if it does not. Needs the
/// slide behind it.
#let get-pages(first, last, slide) = if slides.at(slide).frozen {
  first.at(slide + 1) - last.at(slide)
} else {
  first.at(slide + 1) - first.at(slide)
}

/// What the slide `slide` starts with.
#let get-expected(slide) = {
  let first = query(<first-page>).map(mark => mark.value)
  let last = query(<last-page>).map(mark => mark.value)
  let pages = range(slide).map(get-pages.with(first, last))
  // What every page of a slide counts: its header, if it has one, and its footer.
  let get-headers(part) = int(part.header)
  let ends = 0
  for (part, count) in slides.zip(pages) {
    let start = if part.reset { 0 } else { ends }
    ends = (
      start + part.preamble + (get-headers(part) + 1) * count + part.footnotes
    )
  }
  let part = slides.at(slide)
  let start = if part.reset { 0 } else { ends }
  let total(counted) = range(slide)
    .map(before => counted(slides.at(before)) * pages.at(before))
    .sum(default: 0)
  (
    footnote: start + part.preamble + get-headers(part),
    equation: get-headers(part)
      + total(part => get-headers(part) + 1)
      + range(slide).map(before => slides.at(before).equations).sum(default: 0),
    image: get-headers(part) + total(get-headers),
    table: get-headers(part) + total(get-headers),
    footers: pages.sum(default: 0),
    preambles: pages.sum(default: 0) + 1,
  )
}

// The last slide runs over several pages too.
#slide(config: reset-off)[
  #mark-slide
  #record-start(5)
  #pause
  #mark-last(2)
  #only(2, lines)

  #check-records(get-expected, (3, 1, 2, 1, 2))

  #context {
    let first = query(<first-page>).map(mark => mark.value)
    let last = query(<last-page>).map(mark => mark.value)
    assert.eq(first.len(), slides.len())
    for slide in (0, 3, 4) {
      assert(
        get-pages(first, last, slide) > 1,
        message: "slide " + str(slide) + " has one page",
      )
    }
  }
]
