---
sidebar_position: 6
---

# Theorion

Touying can work properly with the [Theorion](https://github.com/OrangeX4/typst-theorion) package, you can directly use the [theorion](https://github.com/OrangeX4/typst-theorion) package. Additionally, you can use `#set heading(numbering: "1.1")` to set numbering for sections and subsections.

**Note: To make animation commands like `#pause` work properly with theorion, you need to use `config-common(frozen-counters: (theorem-counter,))` to bind counters that need to be frozen.**

```example
#import "@preview/touying:0.8.0": *
#import themes.university: *
#import "@preview/numbly:0.1.0": numbly
#import "@preview/theorion:0.6.0": *
#import cosmos.clouds: *
#show: show-theorion

#show: university-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (theorem-counter,)),  // freeze theorem counter for animation
)

#set heading(numbering: numbly("{1}.", default: "1.1"))

= Theorems

== Prime numbers

#definition[
  A natural number is called a #highlight[_prime number_] if it is greater
  than 1 and cannot be written as the product of two smaller natural numbers.
]
#example[
  The numbers $2$, $3$, and $17$ are prime.
  @cor_largest_prime shows that this list is not exhaustive!
]

#pause

#theorem(title: "Euclid")[
  There are infinitely many primes.
]

#pagebreak(weak: true)

#proof[
  Suppose to the contrary that $p_1, p_2, dots, p_n$ is a finite enumeration
  of all primes. Set $P = p_1 p_2 dots p_n$. Since $P + 1$ is not in our list,
  it cannot be prime. Thus, some prime factor $p_j$ divides $P + 1$. Since
  $p_j$ also divides $P$, it must divide the difference $(P + 1) - P = 1$, a
  contradiction.
]

#corollary[
  There is no largest prime number.
] <cor_largest_prime>
#corollary[
  There are infinitely many composite numbers.
]

#theorem[
  There are arbitrarily long stretches of composite numbers.
]

#proof[
  For any $n > 2$, consider $
    n! + 2, quad n! + 3, quad ..., quad n! + n
  $
]
```
## Why `frozen-counters` is Required

Touying renders each subslide by re-evaluating slide content. Without `frozen-counters`, Theorion's internal `theorem-counter` would increment on every subslide, causing theorem numbers to jump unexpectedly.

`config-common(frozen-counters: (theorem-counter,))` tells Touying to capture the counter value at the start of each slide and restore it before rendering each subslide, so theorem numbers remain consistent across animation steps.

## Multiple Counter Types

If you also have figure counters that should be frozen:

```typst
config-common(frozen-counters: (theorem-counter, counter(figure.where(kind: image))))
```

## Inherited Levels Before the First Heading

A counter that takes the levels of the headings, for example after `#set-inherited-levels(1)`, loses its count when it is set back if no heading with a number has been shown yet. The theorems then restart at 1 on a later subslide and touying warns that the counter ends with another value in the dry run. Add `#set-leading-zero(true)` to keep the count, or put a numbered heading in front of the first theorem.

## Animations Inside a Theorem

Theorion lays out the body of a theorem inside a `context`, where touying cannot see a `#pause`. So `#theorem[A. #pause B.]` errors with "Unsupported mark ...".

Wrap each environment you animate once, and the body works like any other slide content:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #import "@preview/theorion:0.6.0": *
>>> #import cosmos.clouds: *
>>> #show: show-theorion
>>> #show: simple-theme.with(
>>>   aspect-ratio: "16-9",
>>>   config-common(frozen-counters: (theorem-counter,)),
>>> )
#let theorem = touying-reduce.with(theorem)
#let lemma = touying-reduce.with(lemma)
#let proof = touying-reduce.with(proof)

== Primes

#theorem(title: "Euclid")[
  There are infinitely many primes. #pause
  #lemma[Every $n > 1$ has a prime factor.] <factor>
]

#proof[
  Take $P = p_1 p_2 dots p_n + 1$. #pause
  By @factor some prime divides $P$, but no $p_i$ does.
]
```

The same works for `definition`, `corollary`, `example`, `solution` and the other environments, and of course for `#uncover`, `#only`, `#meanwhile`, etc. Touying cuts the body for every subslide and covers the hidden part with the cover method of the slide, so the box keeps its size. The counter freezing is unchanged compared to a not-animated environment and works as you would expect.

Note that, if the last block equation of a proof is still covered, the QED symbol sits on a line of its own below it until the equation shows. A wrapped environment inside a `context` of your own is rejected with the "Unsupported mark" error, as a `#pause` there is. After a `#pause`, a wrapped environment that contains `#uncover` or `#only` shows its frame before its turn, with only the covered body inside.

## Cosmos Styles

Theorion ships with several visual styles. The example above uses `cosmos.clouds`. Others include `cosmos.fancy`, `cosmos.aurora`, and more. See the [Theorion documentation](https://github.com/OrangeX4/typst-theorion) for details.
