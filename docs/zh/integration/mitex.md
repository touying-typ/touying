---
sidebar_position: 13
---

# MiTeX

[MiTeX](https://github.com/mitex-rs/mitex) 把 LaTeX 数学公式转换为 Typst 数学公式。当你已经有一个 LaTeX 公式，并且想把它直接贴进幻灯片而不必重写一遍时，它很有用。大致如下：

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

## 逐步显示公式

Touying 为此提供了 `touying-mitex`。把 `mitex` 函数和 LaTeX 代码传给它，并在公式应当停顿的地方写 `\pause`：

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme
#import "@preview/mitex:0.2.7": *

#touying-mitex(mitex, `
  f(x) &= \pause x^2 + 2x + 1  \\
      &= \pause (x + 1)^2  \\
`)
```

