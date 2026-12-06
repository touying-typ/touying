---
sidebar_position: 4
---

# CeTZ Plot

[cetz-plot](https://github.com/cetz-package/cetz-plot) 可以在 [CeTZ](./cetz.md) 画布中绘制函数图、柱状图等。

若要逐个显示图中的数据系列，请创建一个 reducer，让它绘制包含该图的画布。所有 `plot.add(..)` 调用放在同一个 `{..}` 块中，`pause` 以数组 `(pause,)` 的形式放在它们之间。尚未出现的数据系列不会被绘制，但坐标轴已经具有最终的大小，因此数据系列出现时图形不会发生跳动：

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#import "@preview/cetz:0.5.3"
#import "@preview/cetz-plot:0.1.4": plot

#let cetz-plot-plot = touying-reducer.with(
  reduce: (..args) => cetz.canvas(plot.plot(..args)),
  cover: item => (
    item.first() + (label: none, plot-stroke: (..) => (), plot-fill: (..) => ()),
  ),
)

#show: simple-theme.with(aspect-ratio: "16-9")

== A Plot

#cetz-plot-plot(size: (8, 5), x-tick-step: 1, y-tick-step: 1, {
  plot.add(((0, 0), (1, 1), (2, 4), (3, 9)), label: [Squares])
  (pause,)
  plot.add(((0, 0), (1, 2), (2, 4), (3, 6)), label: [Doubles], fill: true)
  (pause,)
  plot.add-hline(5)
})
```

这个 cover 函数会清空绘制数据系列及其图例项的内容。`plot.plot` 的选项（如 `size`）写在调用中。

## 注意事项

- 若要显示整幅图，或显示图旁边的其他画布命令，则不需要这个 reducer。请使用 `touying-reduce.with(cetz)`，并像 [CeTZ](./cetz.md) 页面那样在命令之间放上 `(pause,)`。只有想为 cetz-plot 本身添加动画时才需要它。注意：目前尚不支持把带动画的 cetz-plot 嵌套在带动画的 cetz 图形中。
- 上面的 cover 适用于 `plot.add`、`plot.add-bar`、`plot.add-hline` 和 `plot.add-fill-between`。`plot.annotate(..)` 不会被它隐藏，而是从一开始就显示。
- `figure` 的标题位于其内容之后，因此内容中的 `pause` 会让标题一直隐藏到内容完整为止。若想更早显示标题，请让标题以 `#meanwhile` 开头，例如：`#figure(caption: [#meanwhile ..])[ #cetz-plot-plot(..) ]`。
