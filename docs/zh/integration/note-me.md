---
sidebar_position: 14
---

# Note-me

[note-me](https://github.com/FlandiaYingman/note-me) 提供 `#note`、`#tip`、`#important`、`#warning` 和 `#caution` 等提示框。

它不需要包装器，也不需要冻结计数器。它的内容就是普通内容，因此 `#pause`、`#uncover` 和 `#only` 都可以在提示框内部使用：

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#import "@preview/note-me:0.6.0": *

#show: simple-theme.with(aspect-ratio: "16-9")

== Alerts

#note[First this. #pause Then this.]

#pause

#warning[Careful here.]
```
