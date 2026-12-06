---
sidebar_position: 14
---

# Note-me

[note-me](https://github.com/FlandiaYingman/note-me) は、`#note`、`#tip`、`#important`、`#warning`、`#caution` などの注記ボックスを作成します。

ラッパーも固定するカウンターも不要です。本文は通常の内容なので、`#pause`、`#uncover`、`#only` は注記ボックスの中でも使えます。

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
