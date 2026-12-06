---
sidebar_position: 9
---

# Great Theorems

[great-theorems](https://github.com/jbirnick/typst-great-theorems) は、定理、補題、証明のブロックを作成します。番号を付けるカウンターはユーザーが渡すものなので、そのカウンターを自分で固定してください。

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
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

固定しないと、`#pause` のたびに番号が飛び、Theorem 1がTheorem 3に、次にTheorem 5になります。`#pause`、`#uncover`、`#only` はブロックの本文の中でそのまま使え、ラベルと参照も動作します。

## 知っておくと便利なこと

- `mathblock` に渡すカウンターはすべて固定してください。たとえば定理用と補題用に1つずつある場合は `frozen-counters: (thm-counter, lemma-counter)` とします。[headcount](https://typst.app/universe/package/headcount/) と併用するカウンターも同様で、渡したカウンターオブジェクトを固定してください。固定しないと、`numbering: dependent-numbering("1.1")` では、同じ定理が連続するサブスライドで1.1、1.2、1.3と番号付けされます。
- 証明の終了記号は、その証明の最後のサブスライドでのみ表示されます。
