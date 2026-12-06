---
sidebar_position: 19
---

# Theorion

[Theorion](https://github.com/OrangeX4/typst-theorion) makes theorems, definitions, proofs and other environments with numbers. Touying works with it. Tell touying about the counter of its theorems, so that the numbers stay the same on every subslide:

```typst
config-common(frozen-counters: (theorem-counter,))
```

You can use `#set heading(numbering: "1.1")` to number sections and subsections, and the theorems take their numbers from them.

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

## Animation inside a theorem

Theorion builds the body of a theorem in a `context`, where touying cannot see a `#pause`. So `#theorem[A. #pause B.]` fails with "Unsupported mark ...". Wrap each environment that you animate once, and its body works like any other slide content:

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

The same works for `definition`, `corollary`, `example`, `solution` and the other environments, and for `#uncover`, `#only`, `#meanwhile` and so on. Touying cuts the body for every subslide and covers the hidden part, so the box keeps its size.

## Good to know

- Without `frozen-counters`, the counter of the theorems would count again on every subslide, and the numbers jump: Theorem 1, then Theorem 3, then Theorem 5.
- If you have more counters that should stay the same, list them too, for example a counter for figures:

  ```typst
  config-common(frozen-counters: (theorem-counter, counter(figure.where(kind: image))))
  ```

- A counter that takes the levels of the headings, for example after `#set-inherited-levels(1)`, loses its count when it is set back, if no heading with a number has been shown yet. The theorems then restart at 1 on a later subslide, and touying warns that the counter ends with another value in the dry run. Add `#set-leading-zero(true)` to keep the count, or put a numbered heading in front of the first theorem.
- If the last block equation of a proof is still covered, the QED symbol sits on a line of its own below it until the equation shows.
- A wrapped environment inside a `context` of your own is rejected with the "Unsupported mark" error, as a `#pause` there is.
- After a `#pause`, a wrapped environment that contains `#uncover` or `#only` shows its frame before its turn, with only the covered body inside.
- Theorion has several visual styles. The example above uses `cosmos.clouds`. Others include `cosmos.fancy`, `cosmos.aurora` and more, see the [Theorion documentation](https://github.com/OrangeX4/typst-theorion).
