// An item that a deck lists twice, or that is a default as well, is frozen once.
// Rewinding it twice would take away twice what a slide added, which for the
// state of ctheorems that only gains entries means entries of the slide before.
// The deck lists a custom counter and a ctheorems state twice, and the counters
// of footnotes, equations and images, which are frozen by default, once more.
//
// Even slides freeze everything and have three subslides, so a doubled rewind
// shows in the records of the slide behind them. The odd slides have two
// subslides and freeze no custom counter, which then moves on every subslide,
// the covered ones too, as a counter of plain Typst does. The last records are
// those of the last even slide, after both kinds.
//
// ctheorems 2.x keeps its counters and entries in contexts, which the dry run
// repeats for the slides, so the deck also needs every layout pass Typst makes.
// The test runs under promoted warnings.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/ctheorems:2.0.0": *
#import thm-themes.ams: *
#import "../../features/frozen/common.typ": *

#let custom = counter("custom")
#let stored = state("thm-stored", ())

#show: thm-rules
#set math.equation(numbering: "(1)")
#set heading(numbering: "1.")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    reset-footnote-number-per-slide: false,
    frozen-counters: (
      counter(footnote),
      counter(math.equation),
      custom,
      custom,
      counter(figure.where(kind: image)),
    ),
    frozen-states: (stored, state("thm-counters", (:)), stored),
  ),
)

#let build-parts() = [
  $ a $
  #footnote[n]
  #figure(rect(width: 1mm, height: 1mm))
  #custom.step()
  #pause
  $ b $
  #custom.step()
]

= Duplicates

// What an even slide counts in all: two equations, one footnote, one figure and
// two steps of the custom counter. An odd slide counts the equations twice, the
// footnotes and the figure once, as they are frozen by default, and the custom
// counter on both of its subslides, covered parts included: four steps.
#for index in range(4) {
  if calc.even(index) {
    slide[
      #context build-record(index, (
        footnote: counter(footnote).get(),
        equation: counter(math.equation).get(),
        custom: custom.get(),
        image: counter(figure.where(kind: image)).get(),
      ))
      #theorem[Theorem #index]
      #lemma[Lemma #index]
      #build-parts()
      #pause
      #proof[Proof #index]
    ]
  } else {
    slide(config: config-common(frozen-counters: ()))[
      #theorem[Theorem #index]
      #build-parts()
    ]
  }
}

#slide[
  #context build-record(4, (
    footnote: counter(footnote).get(),
    equation: counter(math.equation).get(),
    custom: custom.get(),
    image: counter(figure.where(kind: image)).get(),
  ))
  Last
]

// Slides 0 and 2 are even, 1 and 3 odd. Before slide `s`, the slides before it
// count `s` footnotes and images and `2 s` equations, and the custom counter
// moves by two on an even slide and by four on an odd one: `3 s`.
#check-records(
  slide => (
    footnote: (slide,),
    equation: (2 * slide,),
    custom: (3 * slide,),
    image: (slide,),
  ),
  (3, 3, 1),
)

// The entries of ctheorems are only added to, so a rewind that is done twice
// shows in the number that are left: a theorem, a lemma and a proof on an
// even slide, and one theorem on an odd slide, which is laid out on two subslides.
#context assert.eq(thm-state.thm-stored.final().len(), 2 * (3 + 1))
