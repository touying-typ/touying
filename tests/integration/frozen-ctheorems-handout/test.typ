// A handout that does not show the last subslide of a slide replays it from the
// content of the slide, which does not show what ctheorems 2.x does to its
// counters in a `context`. So the theorems that are only in the last subslide of
// a slide, or that come with a hidden pause, must still count for the slides
// behind it, and the heading of a slide, which is in its preamble, for the
// numbers of the theorems under it. The handout shows the first subslide of
// every slide, and every shown page writes down the headings and the counters of
// ctheorems at its end. The expected values are those of the same pages of the
// deck compiled as a presentation (`handout: false`).
//
// A handout of ctheorems 2.x needs `handout: true` for the whole document, so it
// has a test of its own.
//
// Compile-only: it fails on a wrong number and on "did not converge" under
// `tt run --warnings promote`.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/ctheorems:2.0.0": *
#import thm-themes.ams: *

#let record() = context [#metadata((
  counter(heading).get(),
  state("thm-counters", (:)).get().at("Theorem", default: none),
  state("thm-counters", (:)).get().keys().sorted(),
))<handout-record>]
// Records on subslide `k` only.
#let rec(k) = only(k, record())

// (heading counter, counter of the theorems, the counters that have a step), one
// per shown page: the theorems are numbered 1 to 4 under the first heading, and
// the second heading starts again. The remark has no numbering, so it has no
// counter.
#let keys = ("Theorem", "heading")
#let expected = (
  ((1, 1), (1, 1, 1), keys),
  ((1, 1), (1, 1, 2), keys),
  ((1, 1), (1, 1, 4), keys),
  ((1, 2), (1, 2, 1), keys),
)

#let check() = context {
  let found = query(<handout-record>).map(record => record.value)
  assert.eq(found.len(), expected.len(), message: "one record per shown page")
  for (position, value) in found.enumerate() {
    assert.eq(
      value,
      expected.at(position),
      message: "page "
        + str(position + 1)
        + " of the handout holds "
        + repr(value),
    )
  }
}

#show: thm-rules
#set heading(numbering: "1.1")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    handout: true,
    handout-subslides: 1,
    new-section-slide-fn: none,
  ),
)
#set text(size: 12pt)

= Section

== First
#theorem[One]
#remark[Note]
#rec(1)
#pause
#theorem[Two]
#rec(2)

#slide[
  #rec(1)
  #pause
  #theorem[Three]
  #rec(2)
]

#slide[
  #theorem[Four]
  #rec(1)
  #pause
  text
]

== Second
#theorem[Five]
#rec(1)
#pause
#theorem[Six]
#check()
