---
sidebar_position: 9
---

# Great Theorems

[great-theorems](https://github.com/jbirnick/typst-great-theorems) 用于制作定理、引理和证明块。给它们编号的计数器由你提供，而你需要冻结这个计数器：

```example
#import "@preview/touying:0.8.1": *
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

不冻结的话，编号会在每个 `#pause` 处跳变：Theorem 1 变成 Theorem 3，再变成 Theorem 5。`#pause`、`#uncover` 和 `#only` 可以直接在块的内容中使用，标签与引用也同样有效。

## 注意事项

- 请冻结你传给 `mathblock` 的每一个计数器，例如定理一个、引理一个：`frozen-counters: (thm-counter, lemma-counter)`。与 [headcount](https://typst.app/universe/package/headcount/) 一起使用的计数器也是如此：请冻结你传入的那个计数器对象。不冻结的话，`numbering: dependent-numbering("1.1")` 会让同一个定理在连续的子幻灯片上依次被编为 1.1、1.2、1.3。
- 证明末尾的 QED 符号只在该证明的最后一个子幻灯片上显示。
