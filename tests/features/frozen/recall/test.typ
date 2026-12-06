// A slide can be recalled as a whole, which lays it out again as any slide with
// its subslides, or on single pages, which then show pages of a slide that is
// already in the document. Every page of it changes the items again, like any
// page that has the code of the slide on it. The subslides of a slide start from
// the value the slide began with, but recalled pages are no subslides of one
// slide, so they continue from each other: recalled pages count once each.
//
// The deck has two animated slides with a label. The first is recalled as a
// whole and on its last subslide. The second has two waypoints, and is
// recalled on one page for each of them. Every item changes once on every page
// where the slide shows it, unconditionally: a custom counter and state, an
// equation and a footnote that is not covered. Static slides in between write
// down every item, and the last one reads them behind all the recalled pages. The
// test runs under promoted warnings.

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

#let build-records(slide) = context {
  build-record(slide, c.get().first(), group: "counter")
  build-record(slide, log.get(), group: "state")
  build-record(
    slide,
    counter(math.equation).get().first(),
    group: "equation",
  )
  build-record(slide, counter(footnote).get().first(), group: "footnote")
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
  A #pause B
] <first>

#slide[#build-records(0)]

// The first slide again, as a whole.
#touying-recall(<first>)

// And the last page of the first slide of its own, which counts once more.
#touying-recall(<first>, subslides: none)

#slide[#build-records(1)]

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
  // freeze and recall, and the recalled pages once for every page.
  #let changed-before = (1, 3, 4, 6)
  #let get-count(slide) = changed-before.at(slide)
  #let subslides = (1,) * 4
  #check-records(get-count, subslides, group: "counter")
  #check-records(slide => "x" * get-count(slide), subslides, group: "state")
  #check-records(get-count, subslides, group: "equation")
  #check-records(get-count, subslides, group: "footnote")
]
