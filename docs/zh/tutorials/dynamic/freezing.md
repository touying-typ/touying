---
sidebar_position: 8
---

# 动画中的计数器与状态

带有 `#pause` 的幻灯片会为每个子幻灯片各布局一次。其中的一个 figure 会为每个子幻灯片各计数一次，于是同一张幻灯片会先显示 Figure 1，再显示 Figure 2，然后是 Figure 3。Touying 会避免这种情况。它会冻结计数器，使每个子幻灯片都从这张幻灯片开始时的数字起步。

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
>>> #show: simple-theme
#slide[
  #figure(rect(width: 3cm), caption: [First])
  #pause
  #figure(rect(width: 3cm), caption: [Second])
]
```

第一个子幻灯片显示 Figure 1，第二个显示 Figure 1 和 Figure 2。如果手工完成，你需要把 Figure 1 排版两次，并在两次之间重置计数器，而 Touying 会替你完成这件事。后面的幻灯片所继承的计数器状态，就是这张幻灯片的最后一个子幻灯片执行完之后的状态。这意味着，如果 `only` 内部的 figure 没有在最后一个子幻灯片上显示，它们就不会递增各自的计数器。

为了知道一张幻灯片开始时的状态，touying 会在最后一张幻灯片之后，把所有幻灯片再隐藏着完整布局一遍。这份隐藏的副本称为**试运行**（dry run）。没有动画的文档没有试运行。

## 哪些内容会被冻结

默认情况下，touying 会冻结标题、公式、图片和表格 figure 以及脚注的计数器，还有 ctheorems 的状态。其他类型的 figure 需要单独列出，参见[全局设置](../settings.md)。若要冻结你自己的计数器和状态，请把它们列入 `frozen-counters` 和 `frozen-states`。对于 Theorion，请列入它的定理计数器：

```typst
#show: simple-theme.with(config-common(
  frozen-counters: (counter("your-counter"), theorem-counter),
  frozen-states: (state("your-state", ()),),
))
```

对于你自己选用的包，请弄清楚它使用了哪些计数器和状态，并把它们列出来。[集成页面](../../integration/reducer-bindings.md)展示了几个包的做法。如果它的定理、任务或算法所显示的编号在子幻灯片之间跳变，说明列表中缺少了某个计数器或状态。

注意：有些包在它们自己的 `context` 中递增计数器。此时 touying 会发出警告，你需要按照[下文](#告知需要-context-的变更)所述告知 touying 这一变更。

在设置了 `enable-frozen-states-and-counters: false` 的幻灯片上，什么都不会被冻结。在那里，计数器会像普通 Typst 一样，每个子幻灯片各计数一次。

## 讲义

讲义是只包含 `handout-subslides` 所列页面的演示文稿，这样的讲义通常会分发给听众。如何配置讲义，详见[讲义文档](handout.md)。

由于讲义旨在保持演示文稿的视觉效果不变，因此即使某张幻灯片的最后一个子幻灯片没有被显示，后面的幻灯片仍然会从演示文稿中它们应有的起点开始。为此，讲义的试运行比演示文稿所用的试运行更复杂。

如果试运行的文档中没有最后一个子幻灯片，它会仅根据这张幻灯片的内容重放该子幻灯片。由 `context` 产生的公式、figure 或脚注，例如某个包的定理内容中的公式，或者脚注式引用的脚注，在讲义不显示的子幻灯片中不会被计数，除非用 `touying-notify-contextual-update` 告知了这一变更。

讲义从它的第一张幻灯片开始试运行，因此所有的值都来自试运行，而最后一个子幻灯片未被显示的幻灯片会为这次补算多一轮布局。Typst 最多布局五轮：带有脚注式引用的文档在演示文稿中就已用满五轮，作为讲义则可能需要更多，于是有可能无法收敛。

**Theorion 的特别说明**：使用 theorion 的 `set-inherited-levels(i)` 且 `i>0` 时，计数器会使用标题层级。为了让试运行仍然能正确管理 theorion 的计数器，试运行副本中保存了其幻灯片的每个标题的副本，并带有 `outlined: false`，以便 Theorion 能找到它们。目录或读取已列入目录的标题的主题看不到它们，但普通的 `query(heading)` 能看到。请改写成 `query(touying-select-real(heading))`：它只选取试运行之前的内容，在没有试运行的文档中，它选取的内容与 `heading` 相同。

## 再次显示幻灯片或元素

`touying-recall` 会再次显示你之前显示过的东西：一整张幻灯片、一个 figure、一个表格。它是对过去的回看。这张幻灯片看起来和第一次一模一样，编号也相同，而当它结束后，编号会继续下去，就好像什么都没有重新打印过一样。

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
>>> #set math.equation(numbering: "(1)")
>>> #show: simple-theme
#slide[
  $ a = b $
  #pause
  $ c = d $
] <first>

#slide[Another slide: $ e = f $]

#touying-recall(<first>)

#slide[Back to normal: $ g = h $]
```

被再次显示的幻灯片显示公式 (1) 和 (2)，最后一张幻灯片是 (4)，就好像没有再次显示过任何东西。页脚中的幻灯片编号是原幻灯片的编号，被再次显示的页面不计入总数。不过它们会计入页数。

注意，**只有被冻结的计数器和状态**才会回到过去。如果被再次显示的内容显示了你自己的计数器或状态，请按上文所述把它列入 `frozen-counters` 或 `frozen-states`。

`touying-recall` 显示的是已经打印过的内容，它不会再次运行代码。如果你想在新的位置用新的编号再次渲染内容，请使用 `touying-render`。

在讲义中，被再次显示的幻灯片与在演示文稿中一样工作。被再次显示的元素只有在其原件所在的页面包含在讲义中时才有效。否则请使用 `touying-render`。

## 冻结带来的便利

Touying 会从一张幻灯片中取出它最后一个子幻灯片所做的事，并重放它。你可以递增计数器、重置它、把它设为某个数字，或用 `n => n * 2` 这样的函数修改它，它都会按你所写的方式被重放。状态可以保存任何东西。

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let exercise = counter("exercise")
#show: simple-theme.with(config-common(frozen-counters: (exercise,)))

#let exercise-box(body) = {
  exercise.step()
  block(stroke: 0.5pt, inset: 8pt)[*Exercise #context exercise.display().* #body]
}

#slide[
  #exercise-box[Solve it.]
  #pause
  #exercise-box[Solve it again.]
]

#slide[
  #exercise-box[The next number, on every subslide.]
  #pause
  A hint.
]
```

最后一个子幻灯片之前的子幻灯片所做的事会被有意丢弃。在有三个子幻灯片的幻灯片上，`#only(1)[..]` 或 `#only(2)[..]` 内部的递增会在那里显示，但不会延续到下一张幻灯片。最后一个子幻灯片所做的事会被延续，即使这个递增只存在于最后一个子幻灯片，如 `#only(3)[..]`。任何 `only` 之外的递增在每个子幻灯片上都相同，因此会随最后一个子幻灯片延续一次。

## 演讲者备注

演讲者备注中的公式、figure 和脚注不会改变幻灯片的编号。备注会自行收回它们所做的递增。不允许在备注中手动调用 `counter.update`，因为 touying 很难恢复它们。

## context 表达式中的计数器与状态更新

公式、figure 和脚注元素的常规用法即使在 `context` 中也能正常工作，例如定理的内容，或与其内容等宽的方框。Touying 直接把每一个都算作一次计数器递增。

Touying 很难查看 `context` 块的内部，因此并非所有计数器的变化都能被观察到。你在其中对被冻结的计数器或状态所做的更新，对 touying 来说是个黑盒。下一张幻灯片会从错误的状态和计数器值开始。

如果可以避免，请不要在 context 内部更新你想冻结的状态和计数器。如果确实需要 context，你就必须遵循下面的做法，才能让 touying 仍然能够冻结这些计数器。

### 尽量把变更放在 context 之外

函数常常需要 `context` 来读取某些东西，而变更可以留在它之外：

```typst
#let box-counter = counter("box")
#let wide-box(body) = {
  box-counter.step() // 在 context 之外，因此 touying 能看到它
  context {
    let width = measure(body).width
    block(width: width + 1em, body)
  }
}
```

### 告知需要 context 的变更

如果新的值取决于 `context` 读取到的内容，变更就必须放在其中。假设一个任务的分值是其大小每厘米一分，而宽度只有在 `context` 内才能知道。请用 `touying-notify-contextual-update` 告知 touying 这一变更。它接收一个不带参数的闭包，并返回这次变更：

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let points = counter("points")
#show: simple-theme.with(config-common(frozen-counters: (points,)))

#let task(body) = {
  touying-notify-contextual-update(() => {
    let height = calc.ceil(measure(body).width / 1cm)
    points.update(n => n + height)
  })
  context [#body is worth #points.get().first() Points.]
}

== Tasks
#task[A short task]
#pause
Something else.

== Total
Points so far: #context points.get().first()
#pause
Still the same: #context points.get().first()
```

第二张幻灯片的两行显示的是相同的值。没有这次告知的话，第一行会显示正确的值，第二行则显示 0：touying 不会知道第一张幻灯片改变了计数器。
其工作方式是，touying 会为你提供 context，让你可以查询、测量以及做其他事情，并使用这些值来编写你的更新函数。
但你**必须**在 `points.update(..)` 之外读取你需要的内容，因为 touying 无法重放直接交给 typst 本身的闭包内部。

### 基于位置的更新

变更也可以取决于闭包在文档中所处的位置。请在你会使用 `here()` 的地方使用 `touying-here()`。这个闭包在幻灯片中运行一次，在试运行中也运行一次，而试运行位于文档末尾，所以 `here()` 就会是文档的末尾，对它之前的标题所做的查询会找到所有标题。`touying-here()` 在幻灯片中就是 `here()`，而在试运行中它是该告知在幻灯片中所处的位置，因此两次运行找到的内容相同。请在 `.before(..)` 和 `.after(..)` 中使用它，也在用 `counter.at(..)` 或 `state.at(..)` 读取时使用它：

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let task = counter("task")
#show: simple-theme.with(config-common(frozen-counters: (task,)))

// 任务的编号与其所在幻灯片相同，因此编号通过查询得到。
#let task-box(body) = {
  touying-notify-contextual-update(() => {
    let slides = query(selector(heading.where(level: 2)).before(touying-here()))
    task.update(slides.len())
  })
  context [*Task #task.get().first().* #body]
}

== One
#task-box[First task]
#pause
More text.

== Two
#task-box[Second task]
#pause
More text.
```

如果使用普通的 `here()`，这个例子会警告该计数器在试运行中以另一个值结束。
更一般地说，查询会为每个布局过该元素的子幻灯片各找到该元素的一个副本，因此幻灯片正文中的元素每个子幻灯片都会被计一次。这也是带动画内容的标签需要去重的原因；静态内容则可以设置为只在最后一个子幻灯片上带标签。标题比较特殊：touying 为每张幻灯片只创建一次标题，然后重新打印它们。

### 告知会显示内容的 context（例如来自某个包的内容）

闭包只负责变更。若要通过 `touying-notify-contextual-update()` 注入内容，请写出这段 context 内容，并用 `mirror:` 说明变更是什么。幻灯片会像以前一样显示并运行这段内容，而 touying 会在试运行中运行 mirror：

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let points = counter("points")
#show: simple-theme.with(config-common(frozen-counters: (points,)))

#let task(body) = touying-notify-contextual-update(
  context {
    let height = calc.ceil(measure(body).height / 0.5cm)
    points.update(n => n + height)
    block(stroke: 0.5pt, inset: 8pt, body)
  },
  mirror: () => {
    let height = calc.ceil(measure(body).height / 0.5cm)
    points.update(n => n + height)
  },
)

== Tasks
#task[A short task]
#pause
Something else.

== Total
Points so far: #context points.get().first()
#pause
Still the same: #context points.get().first()
```

同样的形式也适用于包已经在它自己的 `context` 中所做的变更。只需通过 `mirror` 告知它对其计数器和状态做了什么，就能让计数器被正确冻结。

```typst
#touying-notify-contextual-update(
  package-box[A box],
  mirror: () => counter("box").update(n => n * 2 + 1),
)
```

## 当重放与文档不同步时

在每张幻灯片结束时，touying 会把每个被冻结的计数器和状态与试运行中保存的值进行比较。如果它们不同，说明有一个变更没有被看到，touying 就会发出警告：

```
warning: [touying] on slide 1, counter("points") ends with (1,), but the dry run has (0,). Announce changes in a context with touying-notify-contextual-update.
```

请告知这个变更，或者把它移到 `context` 之外。Theorion 和 ctheorems 这样的包会在它们自己的代码中更改计数器和状态。Touying 能识别它们的环境，并会重放它们所做的变更，因此针对这些包的警告说明的是 touying 的缺口，而不是你的幻灯片的问题。请向我们反馈。另有少数已知的边界情况尚未覆盖；要保持 touying 的高效，这些情况很难、甚至不可能修复。

## 位置不当、无法被发现的更新

Touying 会在幻灯片的内容和文档中寻找变更。它看不到 show 规则内部的更新，警告也并不总是能捕捉到它们：

```typst
show emph: it => { counter("x").step(); it }
```

脚注式引用（如样式 `"chicago-notes"`）所产生的脚注，只有在参考文献布局完成之后才存在，比其他脚注晚两轮布局。Touying 会在后面的子幻灯片上收回前一个子幻灯片所产生的脚注，以此回退脚注计数器，使它们按预期编号。如果某张幻灯片自己改变了 `counter(footnote)`，例如用 set 或 `n => n * 2`，并且位于带有这类引用的幻灯片之后，那么编号可能需要比 Typst 默认允许的更多轮布局。此时 Typst 会警告文档没有收敛。

## 当文档无法收敛时

Typst 会反复布局文档直到不再变化，至少两轮，至多五轮。带有 `#pause` 的文档会用掉其中的四轮，而少数组合，例如幻灯片正文中带编号的标题或来自引用的脚注，会用满五轮。读取文档内容的闭包可能需要更多轮，此时 Typst 会警告文档在五次尝试内没有收敛，而且某些子幻灯片上的编号是错误的。请在闭包中少读一些，使用带 `touying-here()` 的查询，或者把变更写在 `context` 之外。请尽量避免复杂的做法。
