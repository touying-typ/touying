// A slide can be recalled as a whole, which lays it out again as any slide with
// its subslides, or on single pages. A recalled page goes back in time: every
// item that the slide changes is set to what it held where the slide started,
// the page shows the numbers of the slide, and behind the recalled pages every
// item has the value it had before them. So a recalled page counts nothing, and
// the slides behind it do not know that it is there.
//
// The deck has two animated slides with a label. The first is recalled as a
// whole and on its last subslide. The second has two waypoints, and is
// recalled on one page for each of them. Every item changes once on every page
// where the slide shows it, unconditionally: a custom counter and state, an
// equation and a footnote that is not covered. Static slides in between write
// down every item, and the last one reads them behind all the recalled pages.
// The first slide writes down what it holds behind its changes, on every
// subslide, and so do its recalled pages, which have to hold the same. The test
// runs under promoted warnings.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#let c = counter("c")
#let log = state("log", "")

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    reset-footnote-number-per-slide: false,
    frozen-counters: (c,),
    frozen-states: (log,),
  ),
)
#set text(size: 8pt)

#let build-records(slide, suffix: "") = context {
  build-record(slide, c.get().first(), group: "counter" + suffix)
  build-record(slide, log.get(), group: "state" + suffix)
  build-record(
    slide,
    counter(math.equation).get().first(),
    group: "equation" + suffix,
  )
  build-record(
    slide,
    counter(footnote).get().first(),
    group: "footnote" + suffix,
  )
  build-record(
    slide,
    utils.slide-counter.get().first(),
    group: "slide" + suffix,
  )
}
#let build-changes() = [
  #c.step()
  #log.update(text => text + "x")
  $ y $
  #footnote[note]
]

// The slides that write down are static, as a recalled page would write down
// again.
#slide[
  #build-changes()
  #build-records(10, suffix: "-first")
  A #pause B
] <first>

#slide[#build-records(0)]

// The first slide again, as a whole.
#touying-recall(<first>)

// And the last page of the first slide of its own, which counts once more.
#touying-recall(<first>, subslides: none)

#slide[#build-records(1)]

// A labelled element, and its copy. Typst makes the copy in a `context`, where
// the dry run cannot look, and it goes back in time as well: it starts from the
// numbers that the element starts from, and leaves every item as it found it.
// The element writes down what it holds in front of its changes, and so does the
// copy. It changes the counters of elements only, which cost no layout pass, and
// every element of the copy is stepped back behind itself, like those of a
// speaker note.
#slide[#block({
  build-records(11, suffix: "-element")
  $ y $
  footnote[note]
})<changes>]

#touying-recall(<changes>)

// An element that is recalled on its own is not made again, it keeps its place and
// does not count, so nothing may be taken back for it.
#slide[$ z $ <lone>]

#touying-recall(<lone>)

// A slide with two waypoints, which shows what its waypoints end with on one page
// for each of them. These pages are recalled in one go, and continue from each
// other as well.
#slide[
  #build-changes()
  #waypoint(<stage-a>, advance: false)
  A
  #waypoint(<stage-b>)
  B
] <waypoints>

#slide[#build-records(2)]

#touying-recall(<waypoints>, subslides: "waypoints")

#slide[
  #build-records(3)
  // What the deck has changed before every record: the slides once, as they
  // freeze, and the recalled pages and elements not at all.
  #let changed-before = (1, 1, 2, 2)
  #let get-count(slide) = changed-before.at(slide)
  #let subslides = (1,) * 4
  #check-records(get-count, subslides, group: "counter")
  #check-records(slide => "x" * get-count(slide), subslides, group: "state")
  // The element changes equations and footnotes as well.
  #let get-elements(slide) = (1, 1, 4, 4).at(slide)
  #check-records(get-elements, subslides, group: "equation")
  #check-records(slide => (1, 1, 3, 3).at(slide), subslides, group: "footnote")
  // The first slide has two subslides and is shown again on its two subslides
  // and on its last one, and every page holds what the slide changed once.
  #let at-first = (1,) * 5
  #check-records(slide => 1, at-first, group: "counter-first")
  #check-records(slide => "x", at-first, group: "state-first")
  #check-records(slide => 1, at-first, group: "equation-first")
  #check-records(slide => 1, at-first, group: "footnote-first")
  // The recalled pages show the number of their slide, and do not count in the
  // total of slides, which the slides behind them number without them. The
  // recalled element has a slide of its own, as any content between slides.
  #check-records(slide => 1, at-first, group: "slide-first")
  #check-records(slide => (2, 3, 9, 10).at(slide), subslides, group: "slide")
  #context assert.eq(utils.last-slide-counter.final().first(), 10)
  // The element and its copy hold what the slide before them changed.
  #let at-element = (1,) * 2
  #check-records(slide => 1, at-element, group: "equation-element")
  #check-records(slide => 1, at-element, group: "footnote-element")
]
