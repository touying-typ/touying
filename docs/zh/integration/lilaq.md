---
sidebar_position: 11
---

# Lilaq

[Lilaq](https://lilaq.org/) 是一个仅基于 Typst 构建的绘图包，不依赖 CeTZ。

若要逐个显示图中的数据系列，请为 `lq.diagram` 创建一个 reducer。把各个数据系列作为参数传入，并在它们之间放上 `pause`。尚未出现的数据系列不会被绘制，但坐标轴已经具有最终的大小，因此数据系列出现时图形不会发生跳动：

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#import "@preview/lilaq:0.6.0" as lq

#let lilaq-diagram = touying-reducer.with(
  reduce: lq.diagram,
  cover: item => item + (plot: (..) => none, label: none),
)

#show: simple-theme.with(aspect-ratio: "16-9")

== A Diagram

#lilaq-diagram(
  width: 10cm, height: 6cm,
  lq.plot((1, 2, 3, 4), (1, 4, 2, 3), label: [Series A]),
  pause,
  lq.bar((1, 2, 3), (2, 3, 1), label: [Bars]),
  pause,
  lq.hlines(2.5, label: [Limit]),
)
```

## 注意事项

- `figure` 的标题位于其内容之后，因此内容中的 `pause` 会让标题一直隐藏到内容完整为止。若想从第一个子幻灯片起就显示标题，请让标题以 `#meanwhile` 开头：`#figure(caption: [#meanwhile ..])[ #lilaq-diagram(..) ]`。
