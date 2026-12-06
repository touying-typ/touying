---
sidebar_position: 14
---

# MiTeX

[MiTeX](https://github.com/mitex-rs/mitex) turns LaTeX math into Typst math. It is useful when you already have a LaTeX equation that you want to paste into a slide without writing it again. Nothing special is needed for a whole equation:

```example
#import "@preview/mitex:0.2.6": *

Write inline equations like #mi("x") or #mi[y].

Also block equations (this case is from #text(blue.lighten(20%), link("https://katex.org/")[katex.org])):

#mitex(`
  \newcommand{\f}[2]{#1f(#2)}
  \f\relax{x} = \int_{-\infty}^\infty
    \f\hat\xi\,e^{2 \pi i \xi x}
    \,d\xi
`)
```

## Reveal an equation step by step

Touying has `touying-mitex` for that. Pass it the `mitex` function and the LaTeX code, and write `\pause` where the equation should stop:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme
#import "@preview/mitex:0.2.6": *

#touying-mitex(mitex, `
  f(x) &= \pause x^2 + 2x + 1  \\
      &= \pause (x + 1)^2  \\
`)
```

## Good to know

- `\pause` is only understood by `touying-mitex`. In a plain `mitex` call it is not a command.
