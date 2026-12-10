---
sidebar_position: 13
---

# MiTeX

[MiTeX](https://github.com/mitex-rs/mitex) はLaTeXの数式をTypstの数式に変換します。すでにあるLaTeXの数式を書き直さずにスライドへ貼り付けたいときに便利です。次のようになります。

```example
#import "@preview/mitex:0.2.7": *

Write inline equations like #mi("x") or #mi[y].

Also block equations (this case is from #text(blue.lighten(20%), link("https://katex.org/")[katex.org])):

#mitex(`
  \newcommand{\f}[2]{#1f(#2)}
  \f\relax{x} = \int_{-\infty}^\infty
    \f\hat\xi\,e^{2 \pi i \xi x}
    \,d\xi
`)
```

## 数式を段階的に表示する

Touyingにはそのための `touying-mitex` があります。`mitex` 関数とLaTeXコードを渡し、数式を止めたい位置に `\pause` と書きます。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#show: simple-theme
#import "@preview/mitex:0.2.7": *

#touying-mitex(mitex, `
  f(x) &= \pause x^2 + 2x + 1  \\
      &= \pause (x + 1)^2  \\
`)
```
