---
sidebar_position: 16
---

# Showybox

[showybox](https://github.com/Pablo-Gonzalez-Calderon/showybox-package) は、タイトル、フッター、影を備えたカラフルなボックスを作成します。

ボックスの本文の中で `#pause`、`#uncover`、`#only` を使うには、`showybox` を `touying-reduce` で一度ラップします。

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

## 知っておくと便利なこと
- Showyboxがボックスを数えるのに使う `counter("showybox-id")` は固定しないでください。見た目は何も変わらず、レイアウトが1回余分に必要になるだけです。
- タイトル、フッター、そのほかのオプションは、通常どおり呼び出しに渡します。
