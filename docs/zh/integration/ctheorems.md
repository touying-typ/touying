---
sidebar_position: 6
---

# ctheorems

[ctheorems](https://typst.app/universe/package/ctheorems) 用于制作带编号的定理、引理和证明。Touying 会自动冻结 ctheorems 的状态，因此编号无需任何配置，在动画的内部和前后都保持一致。

## 定理内部的动画

ctheorems 2.x 在 `context` 中构建环境的内容，touying 无法在其中看到 `#pause`。把每个需要动画的环境用 `touying-reduce` 包装一次，其内容就和普通幻灯片内容一样工作了：`#uncover`、`#only` 等都可以使用，调用之后的标签也同样有效：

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

## 注意事项

- 对 ctheorems 1.x 的支持已被弃用，并将在 v0.9.0 中移除，但目前它在原位构建内容，因此 `#pause` 无需包装器即可使用。
