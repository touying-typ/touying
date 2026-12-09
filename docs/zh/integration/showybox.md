---
sidebar_position: 16
---

# Showybox

[showybox](https://github.com/Pablo-Gonzalez-Calderon/showybox-package) 提供带有标题、页脚和阴影的彩色方框。

若要在方框内容中使用 `#pause`、`#uncover` 和 `#only`，请用 `touying-reduce` 把 `showybox` 包装一次：

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/showybox:2.0.4": showybox

#let showybox = touying-reduce.with(showybox)

#show: simple-theme.with(aspect-ratio: "16-9")

== Boxes

#showybox(title: "Note", footer: [Same box, same size])[
  First this. #pause
  Then this.
]
```

## 注意事项

- 不要冻结 `counter("showybox-id")`，Showybox 用它给方框计数。冻结它不会带来任何可见的变化，反而多一轮布局。
- 标题、页脚等其他选项照常写在调用中。
