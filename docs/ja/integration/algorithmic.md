---
sidebar_position: 2
---

# Algorithmic

[algorithmic](https://github.com/typst-community/typst-algorithmic) は、`If`、`While`、`Assign` のような関数で擬似コードを組版し、番号付きの図に入れます。

行を1つずつ表示するには、`algorithm-figure` をreducerに渡します。各行を1つの引数として書き、その間に `pause` を置きます。まだ表示されていない行は省かれます。アルゴリズムの番号は固定する必要があります。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/algorithmic:1.0.7": *

#show: style-algorithm

#let algorithmic-algorithm-figure = touying-reducer.with(
  reduce: algorithm-figure,
  cover: _ => (),
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    frozen-counters: (counter(figure.where(kind: "algorithm")),),
  ),
)

== Binary Search

#algorithmic-algorithm-figure(
  "Binary Search",
  Assign[$l$][$1$],
  pause,
  Assign[$r$][$n$],
  pause,
  While($l <= r$, {
    Assign[$m$][$(l + r) / 2$]
    Return[$m$]
  }),
  pause,
  Return[*null*],
)

== The next slide

#algorithmic-algorithm-figure("Another one", Assign[$x$][$1$])
```

すべてのアルゴリズムは種類 `"algorithm"` の図であり、Touyingはそのカウンターを自動では固定しません。固定しないと、アルゴリズムはサブスライドごとに新しい番号を受け取り、Algorithm 1、Algorithm 2、Algorithm 3となります。固定すると、最初のスライドはすべてのサブスライドでAlgorithm 1を表示し、次のスライドがAlgorithm 2を表示します。行が現れるにつれて図は下方向に伸び、最初の行は動きません。`supplement` のような `algorithm-figure` のオプションは、呼び出しに渡します。

## 知っておくと便利なこと

- アニメーション関数は、algorithmicのコマンドの間（並びの階層）でしか使えず、コマンドの内部では使えません。つまり、現時点ではwhileブロックをアニメーション化できません。入れ子のreducerによる対応が予定されています。
- 表示したアルゴリズムを参照するには、reducerにラベルを付けます。`#algorithmic-algorithm-figure(..)<alg:search>` のようにします。すると `@alg:search` は最後のサブスライドのアルゴリズムを指します。

## 隠した行の領域を保つ

`cover: _ => ()` ではカバーされた行が取り除かれるため、レイアウトがずれます。領域を保つには、行を取り除くのではなく隠します。次のカバーは、行と、`If` や `While` の内部のすべての行を隠します。行番号は表示されたままです。

```typst
#let hide-lines(item) = if type(item) == array {
  item.map(hide-lines)
} else if type(item) == dictionary {
  item + (body: hide-lines(item.body))
} else { hide(item) }

#let algorithmic-algorithm-figure = touying-reducer.with(
  reduce: algorithm-figure,
  cover: hide-lines,
)
```
