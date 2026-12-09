// A recalled theorem or slide goes back in time: it shows the number that the
// original shows, and the counter has the value behind it that it had in front of
// the recall, so the next theorem is numbered as if there was no recall. A labelled
// theorem is a copy that Typst makes in a `context`, where the dry run cannot look,
// and the check of touying that a slide ends with the values of its dry run, which
// this test runs under promoted warnings, has to hold behind it. The dry run only
// exists if a slide is animated, so one comes first.
//
// The deck, in the order of its slides, with the number of the theorem counter
// behind each theorem:
//   Lead (animated)
//   One (1), labelled `t1` and `s1`, animated
//   Two (2)
//   recall of `t1`: shows Theorem 1
//   Three (3)
//   recall of `s1`: shows One, as a whole
//   Four (4), writes down its counter
// Every recall costs a layout pass, which Typst limits to five, so the deck
// writes down only once, behind all of them.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import "../../features/frozen/common.typ": *
#import cosmos.clouds: *
#show: show-theorion
// The counter shows one level of the headings, of which there is none: its
// value has a zero in front, which reading leaves out and setting takes in.
#set-inherited-levels(1)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    new-section-slide-fn: none,
    frozen-counters: (theorem-counter,),
  ),
)

#let build-theorem-record(slide) = context build-record(
  slide,
  (theorem-counter.get)().last(),
  group: "theorem",
)

#slide[Lead #pause animated]

#slide[
  #theorem[One]<t1>
  #pause
  More
] <s1>

#slide[
  #theorem[Two]
]

#touying-recall(<t1>)<copy>

#slide[
  #theorem[Three]
  Three.
]

#touying-recall(<s1>)

#slide[
  #theorem[Four]
  #build-theorem-record(4)
]

#context {
  // The numbers that the theorems are shown with: the original and its copy hold
  // the same value in front of the theorem.
  let at(name) = (theorem-counter.at)(query(name).first().location())
  assert.eq(at(<copy>), at(<t1>))
  assert.eq((theorem-counter.final)().last(), 4)
}

// The slide behind the recalls starts from where the slides in front of them
// left the counter.
#check-records(slide => slide, (1,), group: "theorem")
