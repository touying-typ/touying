---
sidebar_position: 7
---

# 路标

路标允许你为幻灯片动画时间线中的位置命名，并通过标签引用它们，而不是使用硬编码的 subslide 编号。这使得动画更容易维护——在路标之前插入 pause 或新项目时，后续内容会自动调整位置。再也不需要自己数 subslide 了。

## 基本用法

使用 `#waypoint(<label>)` 标记一个命名位置，然后在 `#uncover`、`#only` 或 `#effect` 中使用该标签：

```typst
#slide[
  Base content.
  #waypoint(<step-a>)
  #uncover(<step-a>)[Uncovered from step-a.]
  #waypoint(<step-b>)
  #only(<step-b>)[Only during step-b.]
]
```

每个前向路标（默认行为）会创建一个新的 subslide。这里 `<step-a>` 在 subslide 2 触发，`<step-b>` 在 subslide 3 触发。

## 隐式路标

当你直接将一个新标签传递给 `#uncover`、`#only`、`#effect` 或 `#item-by-item` 时，会自动生成一个隐式路标——无需单独调用 `#waypoint`：

```typst
#slide[
  First content.
  #uncover(<reveal>)[Appears from here.]
  #only(<final>)[Only on the last step.]
]
```

每个标签的隐式路标只会注册一次（首次出现生效），因此对同一标签的多次引用共享同一位置。

## item-by-item 与路标

`#item-by-item` 接受标签作为其 `start` 参数。项目从该路标的位置开始逐个显示：

```typst
#slide[
  #item-by-item(start: <list>)[
    - Alpha
    - Beta
    - Gamma
  ]
  #only(<done>)[All items revealed.]
]
```

这将产生 5 个 subslides：项目分别出现在 2、3、4（隐式 `<list>` 路标前进到 subslide 2），`<done>` 在 subslide 5 触发。

> 注意：路标会捕获其后的所有 subslides 直到下一个路标出现。你可以把它们想象成带标题的小节。

## 非前向路标

默认情况下，路标会推进 subslide 计数器。使用 `advance: false` 可以标记位置而不创建新的 subslide：

```typst
#slide[
  #waypoint(<here>, advance: false)
  Content at the current position.
]
```

## 层级标签

路标标签可以用 `:` 分隔构成层级，例如 `<part:intro>` 和 `<part:main>`。引用父标签 `<part>` 时，所有以 `part:` 开头的路标会被合并起来，得到覆盖它们的整个范围：

```typst
#slide[
  #waypoint(<part:intro>)
  Intro

  #waypoint(<part:main>)
  Main

  #uncover(<part>)[Shown from the first part: waypoint on.]

  #effect(text.with(fill: red), <part:main>)[Highlighted only during main.]
]
```

父标签不需要单独声明，只要存在任意一个以它为前缀的子路标即可。标签只需在单张幻灯片内唯一，不必全局唯一。

## 路标标记

如需更精细的控制，可以使用路标标记（`wp-m`）来引用路标范围的特定部分：

| 标记 | 含义 |
|---|---|
| `from-wp(<label>)` | 从路标的第一个 subslide 起直到幻灯片结束的所有 subslides（包含第一个）。|
| `until-wp(<label>)` | 直到路标的第一个 subslide 之前的所有 subslides（不包含它）。|
| `get-first(<label>)` | 路标范围的第一个 subslide。|
| `get-last(<label>)` | 路标范围的最后一个 subslide。|
| `prev-wp(<label>)` | 给定路标的前一个路标。|
| `next-wp(<label>)` | 给定路标的后一个路标。|
| `not-wp(<label>)` | 不在路标范围内的所有 subslides。|

```typst
#slide[
  #waypoint(<mid>)
  #uncover(<mid>)[Visible during mid.]
  #waypoint(<end>)
  #uncover(from-wp(<mid>))[From mid onward.]
  #only(prev-wp(<end>))[Only before end starts.]
]
```

你甚至可以组合使用路标标记来指定确切的行为：

```typst
#slide[
  #waypoint(<mid>, advance:false)
  #uncover(<mid>)[Visible during mid.]
  #pause
  Second mid.
  #waypoint(<end>)
  End.

  #only(not-wp(get-first(<mid>)))[Soon finished.]
]
```

## 综合示例

如前所述，路标会捕获其后的一系列 subslides，你也可以复用路标来引用整个范围。

```typst
#slide(composer: (1fr, 1fr))[
  #item-by-item(start: <steps>)[
    - Step one
    - Step two
    - Step three
  ]
  #pause
  Some remark.
  #uncover(<done>)[All done!]
][
  #alternatives(at: (<steps>, <done>))[
    _Working through the steps..._
  ][
    _Complete!_
  ]
]
```

## 显式路标起点

你还可以为路标设置显式的起点值，既可以使用 subslide 索引，也可以使用其他路标。`start` 属于 `#waypoint` 本身，`#uncover`、`#only` 等并不接受 `start` 参数，并且设置它会覆盖 `advance`，也会覆盖路标在内容中的位置。

```typst
#slide(composer: (1fr, 1fr))[
  #item-by-item(start: <steps>)[
    - Step one
    - Step two
    - Step three
  ]
  #pause
  Some remark.
  #waypoint(<done>, start: 4)
  #uncover(from-wp(<done>))[All done, even before the remark!]
][
  #waypoint(<parallel>, start: <done>)
  Explaining stuff.
  #pause
  More explanation.
]
```

这里 `<done>` 被固定在 subslide 4，因此 "All done" 会比 subslide 5 上的备注提前一步显示，而第二栏中的 `<parallel>` 则从 `<done>` 所在的位置开始。

## 全局链接锚点

路标还会在其捕获内容的末尾——也就是该路标最后一个 subslide 处——发出一个链接锚点。如果你的幻灯片标记为 `<myslide>`，路标标记为 `<first-wp>`，那么你就可以通过 `<myslide.first-wp>` 来引用它。幻灯片的标签可以是标题标签（`== Title <myslide>`），也可以是 `#slide[..]` 调用之后的标签（`#slide[..]<myslide>`），它同时也是该幻灯片第一个 subslide 上的锚点。被再次显示的幻灯片副本会把它们命名为 `<myslide:touying-copy-1>` 和 `<myslide:touying-copy-1.first-wp>`，下一个副本命名为 `<myslide:touying-copy-2>`，依此类推，因为同一个标签在文档中只能出现一次。

## 更多示例

有关路标功能的完整示例——包括回调风格的幻灯片、与 CeTZ 和 Fletcher 的集成、`recall-subslide` 以及边界情况——请参阅 [`examples/waypoints.typ`](https://github.com/touying-typ/touying/blob/main/examples/waypoints.typ)。