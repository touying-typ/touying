---
sidebar_position: 1
---

# Algol-code

[algol-code](https://github.com/TimotheAlbouy/algol-code) 用普通的 Typst 列表书写伪代码，关键字和样式由你自己决定。

若要逐行显示，把 `algol` 交给 reducer。之后你照常书写列表，并在想要停顿的地方放上 `#pause`。尚未出现的行会被隐藏，但仍然占据其空间：

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/algol-code:0.1.0": algol

#let algol-code-algol = touying-reducer.with(
  reduce: (..args) => algol(..args.named(), args.pos().join()),
  cover: hide,
)

#show: simple-theme.with(aspect-ratio: "16-9")

== Pseudocode

#algol-code-algol[
  + do something
  #pause
  + *while* still something to do
    + do even more
    #pause
    + and more
  #pause
  + *end*
]
```

之所以需要 reducer，是因为 `algol` 一次性读取整个列表，看不到动画标记和函数。直接对 `algol` 使用简单的 reduce 是行不通的。`algol` 的选项（如 `box-stroke: none`）写在调用中：`#algol-code-algol(box-stroke: none)[..]`。

## 注意事项

带标签的行 `+ do something <line:first>` 只在最后一个子幻灯片上带有该标签。在之前的子幻灯片上，touying 会将其重命名为 `<line:first:touying-subslide-N>`（N 为子幻灯片编号）。
