---
sidebar_position: 2
---

# Algorithmic

[algorithmic](https://github.com/typst-community/typst-algorithmic) 用 `If`、`While`、`Assign` 等函数排版伪代码，并将其放入带编号的 figure 中。

若要逐行显示，把 `algorithm-figure` 交给 reducer。你把每一行写成一个参数，并在它们之间放上 `pause`。尚未出现的行会被省略。算法的编号必须被冻结：

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/algorithmic:1.0.7": *

#show: style-algorithm

#let algorithmic-algorithm-figure = touying-reducer.with(
  reduce: algorithm-figure,
  cover: _ => (),
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    frozen-counters: (counter(figure.where(kind: "algorithm")),),
  ),
)

== Binary Search

#algorithmic-algorithm-figure(
  "Binary Search",
  Assign[$l$][$1$],
  pause,
  Assign[$r$][$n$],
  pause,
  While($l <= r$, {
    Assign[$m$][$(l + r) / 2$]
    Return[$m$]
  }),
  pause,
  Return[*null*],
)

== The next slide

#algorithmic-algorithm-figure("Another one", Assign[$x$][$1$])
```

每个算法都是 `"algorithm"` 类型的 figure，而 touying 不会自动冻结这个计数器。不冻结的话，算法在每个子幻灯片上都会得到新的编号：Algorithm 1、Algorithm 2、Algorithm 3。冻结之后，第一张幻灯片的所有子幻灯片都显示 Algorithm 1，下一张幻灯片显示 Algorithm 2。随着各行出现，figure 向下增长，其第一行不会移动。`algorithm-figure` 的选项（如 `supplement`）写在调用中。

## 注意事项

- 动画函数只能用在 algorithmic 的命令周围，不能用在命令内部。也就是说，目前无法为 while 块添加动画，计划通过嵌套的 reducer 来支持。
- 若要引用逐步显示的算法，请给 reducer 加上标签：`#algorithmic-algorithm-figure(..)<alg:search>`。这样 `@alg:search` 就能在最后一个子幻灯片上找到该算法。

## 保留隐藏行的空间

使用 `cover: _ => ()` 时，被遮盖的行会被移除，版面也就会发生位移。若要保留空间，请隐藏这些行而不是丢弃它们。下面的 cover 会隐藏一行，以及 `If` 或 `While` 内部的所有行，行号仍然显示。

```typst
#let hide-lines(item) = if type(item) == array {
  item.map(hide-lines)
} else if type(item) == dictionary {
  item + (body: hide-lines(item.body))
} else { hide(item) }

#let algorithmic-algorithm-figure = touying-reducer.with(
  reduce: algorithm-figure,
  cover: hide-lines,
)
```
