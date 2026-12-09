// Slides with ctheorems 2.x environments and animation are measured by the
// overflow detection of `breakable: false`, and the document converges. The test
// is compile only and runs with promoted warnings. The deck has no overflow, see
// `features/breakable` for that.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/ctheorems:2.0.0": *
#import thm-themes.ams: *
#import "../common.typ": *

#show: thm-rules
#show: simple-theme.with(
  aspect-ratio: "16-9",
  // The detection is on, with `auto`, as the slides cannot break.
  config-common(breakable: false),
)
#set heading(numbering: "1.")
#set math.equation(numbering: "(1)")
#set text(size: 8pt)

#let record-items(slide) = context {
  build-record(slide, counter(math.equation).get().first(), group: "equation")
  build-record(slide, counter(footnote).get().first(), group: "footnote")
  build-record(
    slide,
    counter(figure.where(kind: image)).get().first(),
    group: "image",
  )
  build-record(
    slide,
    thm-counter.thm-counters.get().at("Theorem", default: (0, 0)).last(),
    group: "theorem",
  )
}

= Detection

== Environments

// Why: an environment that is laid out on every subslide, with a number that
// the rewind of the next subslide takes back.
#slide[
  #theorem[Gauss][The sum of the angles of a triangle is $pi$.]
  #pause
  Second subslide.
  #record-items(0)
]

// Why: environments of four kinds on three subslides. The corollary counts
// below the theorem, the lemma shares its counter, and the proof does not count.
#slide[
  #theorem[One]
  #corollary[Two]
  #pause
  #lemma[Three]
  #proof[Four]
  #pause
  Last subslide.
  #record-items(1)
]

== Everything that counts

// Why: an environment with an equation of its own, next to one in the slide, and a
// proof that numbers its last equation.
#slide[
  #theorem[Pythagoras][$ a^2 + b^2 = c^2 $]
  #pause
  $ e^(i pi) + 1 = 0 $
  #proof[Obvious. $ x = x $]
  #record-items(2)
]

// Why: a figure and footnotes on an animated slide, and an environment behind
// the first pause, which exists on the last subslide only.
#slide[
  #figure(rect(width: 2cm, height: 1cm), caption: [A figure])
  A claim#footnote[A note.]
  #pause
  #theorem[Late]
  Another claim#footnote[Another note.]
  #record-items(3)
]

== Next section

// Why: the counters of the environments start again under a new heading, which
// the width of the page then has to follow, and a slide with an environment and
// no animation has no rewind at all.
#slide[
  #theorem[Fresh start]
  #record-items(4)
]

// Why: a slide that is nearly full (about 410pt of 441pt) with an environment
// on it, which the detection must not report.
#slide[
  #theorem[Long][x]
  #pause
  #lorem(1300)
  #record-items(5)
]

// Why: every slide above is only right if the counters carried over, and the
// detection is only right if the last slide, which has no environment, is
// measured as a slide without one.
#slide[
  Counters at the end.
  #pause
  #record-items(6)
]

// Why: a wrong number would show here, and a document that does not settle ends
// with the records of an earlier layout pass.
#let subslides = (2, 3, 2, 2, 1, 2, 2)
#check-records(
  slide => (0, 0, 3, 3, 3, 3, 3).at(slide),
  subslides,
  group: "equation",
)
#check-records(
  slide => (0, 0, 0, 2, 0, 0, 0).at(slide),
  subslides,
  group: "footnote",
)
#check-records(
  slide => (0, 0, 0, 1, 1, 1, 1).at(slide),
  subslides,
  group: "image",
)
// The sections start the counters of the environments again.
#check-records(
  slide => (1, 3, 1, 2, 1, 2, 2).at(slide),
  subslides,
  group: "theorem",
)
