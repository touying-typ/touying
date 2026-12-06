---
sidebar_position: 7
---

# ctheorems

[ctheorems](https://typst.app/universe/package/ctheorems) makes theorems, lemmas and proofs with numbers. Touying works with it. A theorem keeps its number on every subslide, and the next slide continues from the last number. Touying freezes the states of ctheorems itself, so nothing needs to be configured for the numbers.

## Animation inside a theorem

ctheorems 2.x builds the body of an environment in a `context`, where touying cannot see a `#pause`. So `#theorem[A. #pause B.]` fails with "Unsupported mark ...". Wrap each environment that you animate once with `touying-reduce`, and the body works like any other slide content, `#uncover`, `#only` and a label after the call included:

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

## Good to know

- ctheorems 1.x (deprecated) builds the body in place, so `#pause` works in it without the wrapper.
- The limits of the [Theorion](./theorion.md) page apply here as well: a wrapped environment inside a `context` of your own is rejected, and after a `#pause` a wrapped environment with `#uncover` or `#only` shows its frame before its turn.
