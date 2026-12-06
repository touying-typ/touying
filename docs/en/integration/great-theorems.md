---
sidebar_position: 10
---

# Great Theorems

[great-theorems](https://github.com/jbirnick/typst-great-theorems) makes theorem, lemma and proof blocks. It takes the counter that numbers them from you, and you freeze that counter:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#import "@preview/great-theorems:0.1.2": *
#show: great-theorems-init

#let thm-counter = counter("thm")
#let theorem = mathblock(
  blocktitle: "Theorem", counter: thm-counter, numbering: "1",
)
#let proof = proofblock()

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (thm-counter,)),
)

== Theorems

#theorem[There are infinitely many primes.] <primes>

#pause

#proof(of: <primes>)[Suppose not. #pause Then ... a contradiction.]

== Next Slide

#theorem[A second theorem, numbered 2.]

#pause

See @primes.
```

Without the freeze, the numbers jump on every `#pause`: Theorem 1 becomes Theorem 3, then Theorem 5. Great Theorems steps the counter in plain view, so touying sees it and the freeze is all it takes. A `#pause`, `#uncover` and `#only` work inside the body of a block as they are, and a label with a reference works as well.

## Good to know

- Freeze every counter you pass to `mathblock`, for example one for theorems and one for lemmas: `frozen-counters: (thm-counter, lemma-counter)`. This also holds for a counter you use with [headcount](https://typst.app/universe/package/headcount/): freeze the counter object you pass in. With `numbering: dependent-numbering("1.1")` the theorems were numbered 1.1, 1.2, 1.3 on every subslide.
- Wrapping a block with `touying-reduce.with(theorem)` is not needed here, because the body is not built in a `context`. It does no harm, but it does not replace the freeze.
- The QED sign of a proof shows only on the last subslide of the proof.
