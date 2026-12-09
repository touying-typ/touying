---
sidebar_position: 18
---

# Theorion

[Theorion](https://github.com/OrangeX4/typst-theorion) 用于制作带编号的定理、定义、证明及其他环境。请告诉 touying 它的定理计数器，这样编号才能在每个子幻灯片上保持一致：

```typst
config-common(frozen-counters: (theorem-counter,))
```

你可以使用 `#set heading(numbering: "1.1")` 为 sections 和 subsections 编号，定理的编号会基于它们生成。

```example
#import "@preview/touying:0.8.1": *
#import themes.university: *
#import "@preview/numbly:0.1.0": numbly
#import "@preview/theorion:0.6.0": * // 同时也会把 theorem-counter 导入作用域
#import cosmos.clouds: *
#show: show-theorion

#show: university-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (theorem-counter,)),  // 为动画冻结定理计数器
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

## 定理内部的动画

Theorion 在 `context` 中构建定理的 body，touying 无法在其中看到 `#pause`。因此 `#theorem[A. #pause B.]` 会报错 "Unsupported mark ..."。把每个需要动画的环境包装一次，其 body 就和普通幻灯片内容一样工作了：

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import cosmos.clouds: *
#show: show-theorion
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (theorem-counter,)),
)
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

`definition`、`corollary`、`example`、`solution` 等其他环境同样适用，`#uncover`、`#only`、`#meanwhile` 等也一样。

## 注意事项

- 继承标题层级的计数器（例如在 `#set-inherited-levels(1)` 之后），如果此前还没有显示过带编号的标题，那么在被重置时会丢失计数。此时定理会在后面的某个子幻灯片上从 1 重新开始，并且 touying 会警告该计数器以意外的值结束。请加上 `#set-leading-zero(true)` 以保留计数，或者在第一个定理之前放一个带编号的标题。
- 如果证明末尾的行间公式仍被遮盖，QED 符号会单独占一行，位于它下方，直到该公式显示出来。
- Theorion 内置了多种视觉样式。上面的示例使用的是 `cosmos.clouds`，此外还有 `cosmos.fancy`、`cosmos.aurora` 等，详情请参阅 [Theorion 文档](https://github.com/OrangeX4/typst-theorion)。
