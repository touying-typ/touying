// ctheorems 1.x, deprecated and supported until touying v0.9.0, changes its
// state `thm` in a context in front of every numbered environment, and sets the
// state of its proofs in a context at the end of one. The dry run keeps the
// first context as it is, as it makes no content, and sets the state of the
// proofs itself.
//
// Every slide has a theorem, a lemma that shares its counter, a remark with a
// counter of its own and a proof, all before the first pause, so they are laid
// out on both subslides. Each subslide writes down the states after them:
// the numbers are those of one layout of the slide, and the next slide continues
// from them.
//
// The context that is kept reads the heading counter in the dry run, which costs
// layout passes. A second heading between animated slides with environments does
// not settle within the five that Typst makes, so the deck has one.
//
// Remove together with the `state("thm", ...)` default in `src/configs.typ` when
// touying drops ctheorems 1.x support (planned for v0.9.0).

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/ctheorems:1.1.3": *
#import "../../features/frozen/common.typ": *

#show: thmrules
#show: simple-theme.with(aspect-ratio: "16-9")
#set heading(numbering: "1.")
// Small enough that a slide fits on its page.
#set text(size: 8pt)

#let theorem = thmbox("theorem", "Theorem")
#let lemma = thmbox("theorem", "Lemma")
#let remark = thmplain("remark", "Remark", base: none)
#let proof = thmproof("proof", "Proof")

#let count = 3

= Theorems

== Section

#for index in range(count) {
  slide[
    #theorem[Theorem #index]
    #lemma[Lemma #index]
    #remark[Remark #index]
    #proof[Proof #index]
    #context build-record(index, (
      thm: thmcounters.get(),
      qed: thm-qed-done.get(),
    ))
    #pause
    Subslide two
  ]
}

#check-records(
  index => (
    thm: (
      counters: (
        heading: (1, 1),
        theorem: (1, 1, index * 2 + 2),
        remark: (index + 1,),
      ),
      latest: (index + 1,),
    ),
    qed: true,
  ),
  (2,) * count,
)
