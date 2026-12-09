// ctheorems 2.x changes its states in contexts, which the dry run cannot look
// into, and the figure of an environment does not show its counter. So the dry
// run repeats the change to `thm-counters` of every environment it finds in the
// real last subslide. The entries in `thm-stored` hold numbers from a context,
// so they are not set to a value, but a subslide gives back what the one before
// it added.
//
// Every slide has a theorem, a corollary that counts below it, a lemma that
// shares the counter of the theorem, and a proof, all before the first pause, so
// they are laid out on every subslide. The body of an environment lies in a
// context, where touying cannot see an animation, so the theorem and the proof
// are wrapped by `touying-reduce`: the theorem has a label and an `#uncover`,
// the proof a pause. Each slide writes down the states before them: the numbers
// are those of one layout of the slide, and the next slide continues from them,
// also over a new heading.
//
// An item that a deck lists twice, or that is a default as well, is frozen once.
// Rewinding it twice would take away twice what a slide added, which for the
// state of ctheorems that only gains entries means entries of the slide before.
// The deck lists a custom counter and the ctheorems states twice, and the
// counters of footnotes, equations and images, which are frozen by default, once
// more. Every second slide freezes no custom counter, which then moves on every
// subslide, the covered ones too, as a counter of plain Typst does.
//
// ctheorems 1.x is not tested here: it keeps a boolean under the same key
// `thm-qed-done` that 2.x uses for an array, so one document cannot hold both.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/ctheorems:2.0.0": *
#import thm-themes.ams: *
#import "../../features/frozen/common.typ": *

#let theorem = touying-reduce.with(theorem)
#let proof = touying-reduce.with(proof)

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

// Small enough that a slide fits on its page.
#set text(size: 8pt)

// Four slides, so the last one is only right if the dry run reached it.
#let count = 4
// The slides from here on are under the second heading, which starts the
// counters of the environments again.
#let second-section = 2
#let get-section(index) = if index < second-section { 1 } else { 2 }
// The number of the theorem of a slide in its section.
#let get-theorem-number(index) = (
  (index - if index < second-section { 0 } else { second-section }) * 2 + 1
)
#let build-number(..levels) = numbering("1.1", 1, ..levels)

// The pause of the proof and the one after it make three subslides.
#let subslides = 3

// A slide that freezes no custom counter counts the steps of all subslides, and
// as it moves on every subslide, such a slide does not write the counter down.
#let is-freezing(index) = calc.even(index)
#let get-custom-steps(index) = if is-freezing(index) { 2 } else {
  2 * subslides
}

#let build-parts() = [
  $ a $
  #footnote[n]
  #figure(rect(width: 1mm, height: 1mm))
  #custom.step()
  #pause
  $ b $
  #custom.step()
]

= Theorems

#for index in range(count) {
  // Counters restart under a new heading, and the dry run must follow.
  if index in (0, second-section) {
    [== Section #get-section(index)]
  }
  slide(
    config: if is-freezing(index) { (:) } else {
      config-common(frozen-counters: ())
    },
  )[
    // The label differs per slide, so it is written as a call.
    #[#theorem[Theorem #index #uncover("2-")[and more]]#label(
        "theorem-" + str(index),
      )]
    #corollary[Corollary #index]
    #lemma[Lemma #index]
    #proof[Proof #index #pause and more]
    #context build-record(index, (
      counters: thm-counter.thm-counters.get(),
      qed: state("thm-qed-done", ()).get(),
      footnote: counter(footnote).get(),
      equation: counter(math.equation).get(),
      custom: if is-freezing(index) { custom.get() },
      image: counter(figure.where(kind: image)).get(),
    ))
    #build-parts()
    #if index > 0 [See @theorem-0.]
  ]
}

// Each slide continues from one layout of the one before, on every subslide. A
// slide counts a footnote and an image once, and two equations, whatever it
// freezes.
#check-records(
  index => {
    let section = get-section(index)
    let theorem = get-theorem-number(index)
    (
      counters: (
        heading: (1, section),
        Theorem: (1, section, theorem + 1),
        "Sub-Theorem": (1, section, theorem, 1),
      ),
      qed: (),
      footnote: (index,),
      equation: (2 * index,),
      custom: if is-freezing(index) {
        (range(index).map(get-custom-steps).sum(default: 0),)
      },
      image: (index,),
    )
  },
  (subslides,) * count,
)

// `thm-stored` is append-only, so a replay that adds entries again, or drops
// them, shows in the final list. It is read after the slides, as a read in a
// slide waits for ctheorems and needs more layout passes than Typst makes, with
// or without freezing.
#context {
  let expected = range(count)
    .map(index => {
      let section = get-section(index)
      let theorem = get-theorem-number(index)
      (
        build-number(section, theorem),
        build-number(section, theorem, 1),
        build-number(section, theorem + 1),
        none,
      )
    })
    .flatten()
  assert.eq(thm-state.thm-stored.final().map(thm => thm.number), expected)
}
