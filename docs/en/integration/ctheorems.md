---
sidebar_position: 6
---

# ctheorems

[ctheorems](https://typst.app/universe/package/ctheorems) makes theorems, lemmas and proofs with numbers. Touying freezes the states of ctheorems automatically, so nothing needs to be configured for the numbers. They stay consistent throughout animation in and around.

## Animation inside a theorem

ctheorems 2.x builds the body of an environment in a `context`, where touying cannot see a `#pause`. Wrap each environment that you animate once with `touying-reduce`, and the body works like any other slide content, `#uncover`, `#only`, ..., and a label after the call included:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#import "@preview/ctheorems:2.0.0": *
#import thm-themes.ams: *
#show: thm-rules
#show: simple-theme.with(aspect-ratio: "16-9")
#set heading(numbering: "1.")
#let theorem = touying-reduce.with(theorem)
#let proof = touying-reduce.with(proof)

= Theorems

== Primes

#theorem[Euclid][There are infinitely many primes. #pause Really.] <euclid>

#proof[Take $P = p_1 p_2 dots p_n + 1$. #pause Then $P$ has a prime factor that is no $p_i$, see @euclid.]
```

## Good to know

- ctheorems 1.x support is deprecated and will be removed in v0.9.0, but for now it builds the body in place, so `#pause` works in it without the wrapper.
