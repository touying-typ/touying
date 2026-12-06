// ctheorems 2.x changes its states in contexts, which the dry run cannot look
// into, and the figure of an environment does not show its counter. So the dry
// run repeats the change to `thm-counters` of every environment it finds in the
// real last subslide. The entries in `thm-stored` hold numbers from a context,
// so they are not set to a value, but a subslide gives back what the one before
// it added.
//
// Every slide has a theorem, a corollary that counts below it, a lemma that
// shares the counter of the theorem, and a proof, all before the first pause, so
// they are laid out on all three subslides. Each subslide writes down the states
// after them: the numbers are those of one layout of the slide, and the next
// slide continues from them, also over a new heading.
//
// ctheorems 1.x is not tested here: it keeps a boolean under the same key
// `thm-qed-done` that 2.x uses for an array, so one document cannot hold both.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/ctheorems:2.0.0": *
#import thm-themes.ams: *
#import "../../features/frozen/common.typ": *

#show: thm-rules
#show: simple-theme.with(aspect-ratio: "16-9")
#set heading(numbering: "1.")

// Six slides, so the last one is only right if the dry run reached it.
#let count = 6
// The slides from here on are under the second heading, which starts the
// counters of the environments again.
#let second-section = 3
#let get-section(index) = if index < second-section { 1 } else { 2 }
// The number of the theorem of a slide in its section.
#let get-theorem-number(index) = (
  (index - if index < second-section { 0 } else { second-section }) * 2 + 1
)
#let build-number(..levels) = numbering("1.1", 1, ..levels)

= Theorems

#for index in range(count) {
  // Why: counters restart under a new heading, and the dry run must follow.
  if index in (0, second-section) {
    [== Section #get-section(index)]
  }
  // Why: a sub-counter, a shared counter and a proof (which sets
  // `thm-qed-done`) in one slide, laid out on every subslide.
  slide[
    #theorem[Theorem #index]
    #corollary[Corollary #index]
    #lemma[Lemma #index]
    #proof[Proof #index]
    #context build-record(index, (
      counters: thm-counter.thm-counters.get(),
      qed: state("thm-qed-done", ()).get(),
    ))
    #pause
    Subslide two
    #pause
    Subslide three
  ]
}

// Why: each slide continues from one layout of the one before, on every
// subslide.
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
    )
  },
  (3,) * count,
)

// Why: `thm-stored` is append-only, so a replay that adds entries again, or
// drops them, shows in the final list. It is read after the slides, as a read
// in a slide waits for ctheorems and needs more layout passes than Typst makes,
// with or without freezing.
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
