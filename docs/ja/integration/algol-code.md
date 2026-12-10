---
sidebar_position: 1
---

# Algol-code

[algol-code](https://github.com/TimotheAlbouy/algol-code) は、通常のTypstのリストから擬似コードを記述し、キーワードや装飾はユーザーに任せます。

行を1つずつ表示するには、`algol` をreducerに渡します。リストはいつもどおり書き、止めたい位置に `#pause` を置きます。まだ表示されていない行は隠されますが、その領域は確保されたままです。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/algol-code:0.1.0": algol

#let algol-code-algol = touying-reducer.with(
  reduce: (..args) => algol(..args.named(), args.pos().join()),
  cover: hide,
)

#show: simple-theme.with(aspect-ratio: "16-9")

== Pseudocode

#algol-code-algol[
  + do something
  #pause
  + *while* still something to do
    + do even more
    #pause
    + and more
  #pause
  + *end*
]
```

`algol` はリスト全体を一度に読み取るため、Touyingはその中のアニメーションのマーカーや関数を検出できません。そのためreducerが必要です。`algol` に対する単純なreduceでは動作しません。`box-stroke: none` のような `algol` のオプションは、呼び出しに渡します。`#algol-code-algol(box-stroke: none)[..]` のようにします。

## 知っておくと便利なこと

ラベル付きの行 `+ do something <line:first>` は、最後のサブスライドでラベルが付きます。それより前のサブスライドでは、Touyingはサブスライド N では、ラベルを `<line:first:touying-subslide-N>` という名前に付け替えます。
