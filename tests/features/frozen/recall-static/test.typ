// A recalled slide goes back in time whether a slide is animated or not. This deck
// has no animated slide, so no dry run would exist for a deck that only freezes:
// a copy asks for one, to give back what it has changed, or the slides behind it
// would carry the counters of the slide that it shows. The slide changes a
// counter, a state, an equation and a footnote, and is recalled twice. Every item
// is written down where the slide starts, behind the first recall and behind the
// second, and the number that the slide shows on the copy is the one of the slide.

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

#let build-records(slide) = context {
  build-record(slide, c.get().first(), group: "counter")
  build-record(slide, log.get(), group: "state")
  build-record(
    slide,
    counter(math.equation).get().first(),
    group: "equation",
  )
  build-record(slide, counter(footnote).get().first(), group: "footnote")
  build-record(slide, utils.slide-counter.get().first(), group: "slide")
}

#slide[
  #c.step() #log.update(text => text + "x") $ y $ #footnote[note]
  #build-records(0)
] <changes>

#touying-recall(<changes>)

#slide[#build-records(1)]

#touying-recall(<changes>, subslides: 1)

#slide[#build-records(2)]

// The slide changed every item once, and the copies not at all, so every record
// holds 1, the copies write down what the slide wrote down. The slides behind
// them number on from the slide in front.
#let subslides = (1,) * 5
#check-records(slide => 1, subslides, group: "counter")
#check-records(slide => "x", subslides, group: "state")
#check-records(slide => 1, subslides, group: "equation")
#check-records(slide => 1, subslides, group: "footnote")
#check-records(slide => slide + 1, subslides, group: "slide")
