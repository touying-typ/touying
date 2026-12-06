// A slide can be recalled as a whole, which lays it out again as any slide with
// its subslides, or on single pages, which then show pages of a slide that is
// already in the document. Every page of it changes the items again, like any
// page that has the code of the slide on it. The subslides of a slide start from
// the value the slide began with, but recalled pages are no subslides of one
// slide, so they continue from each other: three recalled pages count three
// times.
//
// The deck has two animated slides with a label. The first is recalled as a
// whole, the second on one subslide and on its last, and the first again on all of
// its three pages one by one. Every item changes once on every page where the
// slide shows it, unconditionally: a custom counter and state, an equation and a
// footnote that is not covered. Static slides in between write down every item,
// and the last one reads them behind all the recalled pages. The test runs under
// promoted warnings.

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
#slide[#build-records(0)]

#slide[
  #build-changes()
  A #pause B #pause C
] <first>

#slide[#build-records(1)]

#slide[
  #build-changes()
  A #pause B
] <second>

#slide[#build-records(2)]

// The first slide again, as a whole.
#touying-recall(<first>)

#slide[#build-records(3)]

// The second slide on a page of its own, and on its last.
#touying-recall(<second>, subslides: 1)
#touying-recall(<second>, subslides: none)

#slide[#build-records(4)]

// The pages of the first slide, one by one.
#touying-recall(<first>, subslides: 1)
#touying-recall(<first>, subslides: 2)
#touying-recall(<first>, subslides: 3)

#slide[#build-records(5)]

// A slide with three waypoints, which shows what its waypoints end with on one
// page for each of them. These pages are recalled in one go, and continue from
// each other as well.
#slide[
  #build-changes()
  #waypoint(<stage-a>, advance: false)
  A
  #waypoint(<stage-b>)
  B
  #waypoint(<stage-c>)
  C
] <waypoints>

#slide[#build-records(6)]

#touying-recall(<waypoints>, subslides: "waypoints")

#slide[#build-records(7)]

// What the deck has changed before every record: the slides once, as they
// freeze and recall, and the recalled pages once for every page.
#let changed-before = (0, 1, 2, 3, 5, 8, 9, 9 + 3)
#let get-count(slide) = changed-before.at(slide)
#let subslides = (1,) * 8
#check-records(get-count, subslides, group: "counter")
#check-records(slide => "x" * get-count(slide), subslides, group: "state")
#check-records(get-count, subslides, group: "equation")
#check-records(get-count, subslides, group: "footnote")
