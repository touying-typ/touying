---
sidebar_position: 6.5
---

# ctheorems

Touying works with the [ctheorems](https://typst.app/universe/package/ctheorems) package. A theorem keeps its number on every subslide, and the next slide continues from the last number. Touying freezes the states of ctheorems itself, so nothing needs to be configured.

ctheorems 2.x lays the body of an environment out in a `context`, where touying cannot see a `#pause`. So `#theorem[A. #pause B.]` errors with "Unsupported mark ...". Wrap each environment you animate once with `touying-reduce`, and the body works like any other slide content, `#uncover`, `#only` and a label after the call included:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #import "@preview/ctheorems:2.0.0": *
>>> #import thm-themes.ams: *
>>> #show: thm-rules
>>> #show: simple-theme.with(aspect-ratio: "16-9")
>>> #set heading(numbering: "1.")
#let theorem = touying-reduce.with(theorem)
#let proof = touying-reduce.with(proof)

= Theorems

== Primes

#theorem[Euclid][There are infinitely many primes. #pause Really.] <euclid>

#proof[Take $P = p_1 p_2 dots p_n + 1$. #pause Then $P$ has a prime factor that is no $p_i$, see @euclid.]
```

The limits of the [Theorion](./theorion.md#animations-inside-a-theorem) section apply here as well.

ctheorems 1.x (deprecated) builds the body in place, so `#pause` works in it without the wrapper.
