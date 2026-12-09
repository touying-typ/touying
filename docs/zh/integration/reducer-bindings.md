---
sidebar_position: 22
---

# 集成你自己的包

根据包的功能，Touying 需要了解关于它的两件事：如何逐段显示它的内容，以及它的哪些计数器和状态必须在每个子幻灯片上保持不变。如果一个包只是用来绘制一幅完整的图形，并且不计数，那么它什么也不需要。请看看你的包提供了什么：

| 这个包…… | 你需要 |
| --- | --- |
| 用自己的计数器或状态给事物计数，如定理、任务或算法 | [冻结计数器或状态](#让数字不再跳变) |
| 有一个带 body 的函数，如定理、方框或提示框，并且你想在 body 中使用 `#pause` | [函数的 `touying-reduce`](#带-body-的函数) |
| 根据元素列表绘制，如图表、函数图、表格或伪代码，并且你想逐个显示这些元素 | [reducer](#逐段显示) |
| 显示代码，并且你想逐行显示 | [`touying-raw`](#逐行显示代码) |
| 另外还在 context 中更新自己的状态 | 在 `mirror` 中重复这些更新，并用 `touying-notify-contextual-update` [告知 touying](#当-touying-发出警告时) |

本节中各个包的页面分别针对一个包演示了上述各种情况。

## 让数字不再跳变

带有 `#pause` 的幻灯片会为每个子幻灯片各布局一次，因此给事物计数的包会在每个子幻灯片上重新计数。本应是 Theorem 1 的定理会变成 Theorem 3，再变成 Theorem 5。Touying 会为公式、图表和脚注避免这种情况。对于某个包的计数器或状态，请把它列入 `frozen-counters` 或 `frozen-states`：

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/great-theorems:0.1.2": *
#show: great-theorems-init

#let thm-counter = counter("thm")
#let theorem = mathblock(
  blocktitle: "Theorem", counter: thm-counter, numbering: "1",
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (thm-counter,)),
)

== Theorems

#theorem[One.]

#pause

#theorem[Two.]
```

### 当 touying 发出警告时

有些包在 `context` 中递增其计数器，touying 很难在那里重现这一过程。此时冻结之后编号仍然不对，touying 会警告该计数器的最终值与预期不同。请包装这个函数，并告知 touying 那个隐藏的变化是什么。gentle-clues 就是这样得到正确的任务编号的：

```typst
#import "@preview/gentle-clues:1.3.3" as gc

#let task(..args) = touying-notify-contextual-update(
  gc.task(..args),
  mirror: () => gc.gc-task-counter.step(),
)

// 并在你的主题配置中：
// config-common(frozen-counters: (gc.gc-task-counter,))
```

`touying-notify-contextual-update` 接收包生成的内容，以及一个函数 `mirror`，该函数执行相同的状态和计数器更新。`mirror` 不接收任何参数，所以如果它需要访问内容，就必须自己用 `query` 去查询。更多细节请参阅[动画中的计数器与状态](../tutorials/dynamic/freezing.md)。如果这个函数还需要在其 body 中使用 `#pause`，请把这个函数交给 `touying-reduce`，[Gentle Clues](./gentle-clues.md) 页面就是这样做的。此时请把告知写在传给 `touying-reduce` 的那个函数内部：`touying-notify-contextual-update` 只接受含有 `context` 的内容，而 `touying-reduce` 本身不提供这样的内容。

## 带 body 的函数

像定理环境这样的函数在 `context` 中构建其 body，在那里无法发现 `#pause`。对该函数使用 `touying-reduce` 可以解决这个问题，之后 `#pause`、`#uncover` 和 `#only` 就能在其 body 中使用了。以这种方式 reduce 内容时，隐藏的内容使用已配置的 cover 函数来遮盖。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import cosmos.clouds: *
#show: show-theorion

#let theorem = touying-reduce.with(theorem)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (theorem-counter,)),
)

== A Theorem

#theorem[
  First this. #pause
  Then this.
]
```

body 必须是最后一个位置参数。它之前的位置参数和所有命名参数会原样传给该函数，因此 `#theorem(title: "Euclid")[..]` 可以正常工作。这适用于 [Theorion](./theorion.md) 和 [ctheorems](./ctheorems.md) 2.x 的环境、[Showybox](./showybox.md) 的方框以及 [Gentle Clues](./gentle-clues.md) 的提示框。

请先尝试不加包装器直接使用该函数。不在 `context` 中构建 body 的包，如 [Great Theorems](./great-theorems.md) 和 [Note-me](./note-me.md)，可以直接在其 body 中使用 `#pause`。

当函数读取的是参数、数组或列表时，这个简单的包装器帮不上忙。[Lovelace](./lovelace.md) 和 [Algol-code](./algol-code.md) 读取一个列表，使用包装器会导致它们的行丢失或错位。[Tblr](./tblr.md)、[Lilaq](./lilaq.md)、[Timeliney](./timeliney.md) 和 [Algorithmic](./algorithmic.md) 把各个部分作为单独的参数。对这些包请使用 reducer。

## 逐段显示

根据元素列表进行绘制的包会一次性取走所有元素并同时绘制。**reducer** 会在每个 `pause` 处切分这些元素，遮盖后面的元素，只把应当绘制的部分交给该包。Touying 需要你提供两样东西：

1. `reduce`：用户调用的函数，如 `cetz.canvas`。它会收到你的命名参数，以及作为位置参数的可见元素。写成 `{..}` 块的元素会作为一个数组传入。
2. `cover`：一个函数，它接收一个被隐藏的元素，并返回同类的、什么也不绘制但保留其空间的东西，如 `cetz.draw.hide.with(bounds: true)`。

如果该包为 touying 所知，或者它以 `touying-reducer-bindings` 的形式公开了自己的绑定，那么 `touying-reduce` 会自动完成其余工作。[CeTZ](./cetz.md) 和 [Fletcher](./fletcher.md) 就是这样工作的：

```typst
#let cetz-canvas = touying-reduce.with(cetz)
```

其他任何包都可以用 `touying-reducer` 手动绑定。对于读取列表的包，如 [Algol-code](./algol-code.md) 和 [Lovelace](./lovelace.md)，你把列表写成一个参数，并在其列表项之间放上 `#pause`。reducer 会把可见的部分合并起来交给该包：

```typst
#let algol-code-algol = touying-reducer.with(
  reduce: (..args) => algol(..args.named(), args.pos().join()),
  cover: hide,
)

#algol-code-algol[
  + do something
  #pause
  + do more
]
```

对于把元素作为单独参数的包，当这些元素是内容时，`hide` 就是合适的 cover。[Tblr](./tblr.md) 的整个 reducer 可以只有一行，因为表格中的内容本来就是各自独立的。

```typst
#let tblr-tblr = touying-reducer.with(reduce: tblr, cover: hide)

#tblr-tblr(columns: 2, [A], [B], pause, [1], [2])
```

reducer 也可以用来切分内容并遮盖必要的部分。在内部，reducer 的解析器会尝试在任意深度的参数、数组和内容中找到动画标记，并在应用 cover 方法之后，把去掉动画标记后的值按原来的结构交给你提供的 reduce 函数。

```typst
let space = [ ].func()
let text = [A].func()

#let tblr-tblr = touying-reducer.with(
  reduce: (..args) => {
    // 把内容树展平成由单个内容块组成的数组，
    // 同时去掉空格、按逗号拆分，并在最后做清理
    let parts = args.pos().first().children
      .filter(it=>it.func()!=space)
      .map(it=>{
        if it.func()==text {
          it.text.split(", ")
        } else {it}
      })
      .flatten()
      .filter(it=>it!="")
      .map(it => {
        if type(it)==str {it.trim(",")}
        else {it}
      })

    tblr(..args.named(), ..parts)
  }, 
  cover: (it)=>{
    if it.func() == space { return none }
    it.text.split(", ").map(hide).join(", ")
  }
)

#tblr-tblr(columns: 2, [A, B, #pause 1, 2])
```


cover 决定隐藏部分的样子。`hide` 保留空间。`_ => none` 则把该部分省略，这通常意味着版面会在整个动画过程中发生位移。哪种 cover 方法适用，取决于具体的包。

当元素不是内容而是字典或数组时，如 [Lilaq](./lilaq.md)、[CeTZ Plot](./cetz-plot.md)、[Timeliney](./timeliney.md) 和 [Algorithmic](./algorithmic.md) 的元素，`hide` 通常不起作用。此时 cover 需要返回该元素修改后的副本（或者返回空数组以省略它）。

```typst
#let lilaq-diagram = touying-reducer.with(
  reduce: lq.diagram,
  cover: item => item + (plot: (..) => none, label: none),
)
```

### 让你自己的包为 touying 所知

如果你编写了一个包，请在其模块的顶层公开一个字典 `touying-reducer-bindings`。每个条目是一个函数，它接收该模块并返回 touying 所需的函数：

```typst
#let touying-reducer-bindings = (
  reduce: module => module.canvas,
  cover: module => module.hide,
)
```

这样用户只需写 `touying-reduce.with(your-package)` 即可。

## 逐行显示代码

`#pause` 不能写在 raw 块内部。请使用 `touying-raw`，并在代码行之间用注释 `// pause` 分隔。像 [Codly](./codly.md) 或 [Zebraw](./zebraw.md) 这样的代码包会照常为代码块设置样式。
