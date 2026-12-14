---
sidebar_position: 12
---

# Lovelace

[Lovelace](https://github.com/andreasKroepelin/lovelace) は、入れ子のリストから擬似コードを記述します。各項目が1行、入れ子の深さがインデント、キーワードはユーザーが自由に決められます。

行を1つずつ表示するには、`pseudocode-list` をreducerに渡します。リストはいつもどおり書き、止めたい位置に `#pause` を置きます。まだ表示されていない行は省かれます。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/lovelace:0.3.1": *

#let lovelace-pseudocode-list = touying-reducer.with(
  reduce: (..args) => pseudocode-list(..args.named(), args.pos().join()),
  cover: _ => none,
)

#show: simple-theme.with(aspect-ratio: "16-9")

== Pseudocode

#lovelace-pseudocode-list(line-numbering: "1.")[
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

行が現れるにつれてリストは下方向に伸び、最初の行は動きません。`line-numbering` のような `pseudocode-list` のオプションは、呼び出しに渡します。

## 知っておくと便利なこと

- `line-label` で付けた行のラベルは、サブスライドごとに行が再描画されるため、「label occurs multiple times」で失敗します。Lovelaceはラベルを独自の値の中に保持しており、Touyingはその名前を変更できません。下の「行を参照する」を参照してください。

## 行を参照する

最後のサブスライドより前では `line-label` に別の名前を与える小さな関数を書き、ラベルが1回だけ出現するようにします。この関数は `touying-fn-wrapper` を通してスライドの `self` を受け取ります。

```typst
#let step-label(name) = touying-fn-wrapper(
  (self: none, name) => line-label(
    if self.subslide == self.at("repeat", default: self.subslide) { name } else {
      label(str(name) + ":touying-subslide-" + str(self.subslide))
    },
  ),
  name,
)

#lovelace-pseudocode-list[
  + do something #step-label(<first>)
  #pause
  + do more
]

See line @first.
```

`@first` は最後のサブスライドの行を指します。
