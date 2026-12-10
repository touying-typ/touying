---
sidebar_position: 6
---

# ctheorems

[ctheorems](https://typst.app/universe/package/ctheorems) は、番号付きの定理、補題、証明を作成します。Touyingはctheoremsの状態を自動的に固定するため、番号のために設定する必要はありません。アニメーション中、番号は定理の内側でも外側でも一貫しています。

## 定理の内部でのアニメーション

ctheorems 2.xは環境の本文を `context` の中で組み立てるため、Touyingは `#pause` を認識できません。アニメーション化する環境を `touying-reduce` で一度ラップすれば、本文はほかのスライド内容と同じように使え、`#uncover` や `#only` など、呼び出しの直後に書いたラベルも使えます。

```example
#import "@preview/touying:0.8.1": *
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

## 知っておくと便利なこと

- ctheorems 1.xのサポートは非推奨で、v0.9.0で削除される予定ですが、今のところは本文をその場で組み立てるため、ラッパーなしでも `#pause` が使えます。
