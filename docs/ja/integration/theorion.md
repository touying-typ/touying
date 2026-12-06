---
sidebar_position: 18
---

# Theorion

[Theorion](https://github.com/OrangeX4/typst-theorion) は、番号付きの定理、定義、証明などの環境を作成します。定理のカウンターをTouyingに伝えると、番号がすべてのサブスライドで同じになります。

```typst
config-common(frozen-counters: (theorem-counter,))
```

`#set heading(numbering: "1.1")` でセクションとサブセクションに番号を付けられ、定理はその番号を引き継ぎます。

```example
#import "@preview/touying:0.8.0": *
#import themes.university: *
#import "@preview/numbly:0.1.0": numbly
#import "@preview/theorion:0.6.0": * //`theorem-counter` もスコープにインポートされる
#import cosmos.clouds: *
#show: show-theorion

#show: university-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (theorem-counter,)),  // アニメーションのために定理カウンターを固定する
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

## 定理の内部でのアニメーション

Theorionは定理の本文を `context` の中で組み立てるため、Touyingは `#pause` を認識できません。そのため `#theorem[A. #pause B.]` は「Unsupported mark ...」で失敗します。アニメーション化する環境を一度ラップすれば、その本文はほかのスライド内容と同じように使えます。

```example
#import "@preview/touying:0.8.0": *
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

同じ方法が `definition`、`corollary`、`example`、`solution` などのほかの環境や、`#uncover`、`#only`、`#meanwhile` などでも使えます。

## 知っておくと便利なこと

- 見出しのレベルを引き継ぐカウンター、たとえば `#set-inherited-levels(1)` の後のカウンターは、番号付きの見出しがまだ一度も表示されていない状態で設定を元に戻すと、カウントが失われます。その場合、後のサブスライドで定理が1から始まり直し、カウンターが想定外の値で終わるとTouyingが警告します。カウントを保つには `#set-leading-zero(true)` を追加するか、最初の定理の前に番号付きの見出しを置いてください。
- 証明の最後のブロック数式がまだカバーされている場合、数式が表示されるまで、証明終了記号はその下の独立した行に表示されます。
- Theorionには複数のビジュアルスタイルがあります。上の例では `cosmos.clouds` を使っています。ほかにも `cosmos.fancy`、`cosmos.aurora` などがあります。[Theorionのドキュメント](https://github.com/OrangeX4/typst-theorion)を参照してください。
