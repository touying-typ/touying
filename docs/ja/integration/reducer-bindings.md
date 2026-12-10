---
sidebar_position: 22
---

# 自作パッケージを連携させる

Touyingがパッケージについて知る必要があることは、パッケージの働きに応じて2つあります。パッケージの内容を少しずつ表示する方法と、どのカウンターや状態をすべてのサブスライドで同じ値に保つ必要があるかです。1つの完成したものを描画するだけで、何も数えないパッケージには、何も必要ありません。使っているパッケージが何をするかを見てください。

| パッケージが…… | 必要なもの |
| --- | --- |
| 定理、タスク、アルゴリズムなど、独自のカウンターや状態で何かを数える | [固定するカウンターや状態](#番号が飛ばないようにする) |
| 定理、ボックス、注記ボックスのように、内容を本文として受け取る関数を持ち、その本文の中で `#pause` を使いたい | [関数を `touying-reduce` で包む](#本文を持つ関数) |
| 図、プロット、表、擬似コードのように、要素のリストから描画し、その要素を順に表示したい | [reducer](#少しずつ表示する) |
| コードを表示し、その行を順に表示したい | [`touying-raw`](#rawブロックを1行ずつ表示する) |
| パッケージが `context` の中で状態やカウンターを更新する | その更新を `mirror` に書き写し、`touying-notify-contextual-update` で通知する（[Touyingが警告を出すとき](#touyingが警告を出すとき)） |

このフォルダーにある各パッケージのページでは、これらのそれぞれを1つのパッケージについて示しています。

## 番号が飛ばないようにする

`#pause` があるスライドはサブスライドごとに1回レイアウトされるため、何かを数えるパッケージは、サブスライドのたびにそれを数え直します。Theorem 1になるはずの定理が、Theorem 3、次にTheorem 5になります。Touyingは数式、図、脚注についてはこれを防いでいます。パッケージのカウンターや状態については、`frozen-counters` または `frozen-states` に列挙します。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/great-theorems:0.1.2": *
#show: great-theorems-init

#let thm-counter = counter("thm")
#let theorem = mathblock(
  blocktitle: "Theorem", counter: thm-counter, numbering: "1",
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (thm-counter,)),
)

== Theorems

#theorem[One.]

#pause

#theorem[Two.]
```

### Touyingが警告を出すとき

パッケージによっては、カウンターを `context` の中で進めるため、Touyingがそれを簡単には再現できません。その場合、固定しても番号は間違ったままで、カウンターが想定と異なる値で終わるとTouyingが警告します。関数をラップし、隠れた変更が何かをTouyingに伝えてください。gentle-cluesはこの方法でタスク番号を正しくしています。

```typst
#import "@preview/gentle-clues:1.3.3" as gc

#let task(..args) = touying-notify-contextual-update(
  gc.task(..args),
  mirror: () => gc.gc-task-counter.step(),
)

// そしてテーマの設定には次のように書く
// config-common(frozen-counters: (gc.gc-task-counter,))
```

`touying-notify-contextual-update` は、パッケージの内容と、同じ状態やカウンターの更新を行う関数 `mirror` を受け取ります。`mirror` は引数を受け取らないため、内容にアクセスしたい場合は、自分で `query` を使って取得する必要があります。詳細は[アニメーションにおけるカウンターと状態](../tutorials/dynamic/freezing.md)を参照してください。関数の本文でも `#pause` が必要な場合は、[Gentle Clues](./gentle-clues.md)のページのように、この関数を `touying-reduce` に渡します。通知は内側に置きます。`touying-notify-contextual-update` は `context` を含む内容しか受け取らず、`touying-reduce` は `context` を与えないからです。

## 本文を持つ関数

定理環境のような関数は、本文を `context` の中で組み立てるため、`#pause` を検出できません。その関数の `touying-reduce` がこれを解決し、本文の中で `#pause`、`#uncover`、`#only` が使えます。このようにreducerで内容を処理するとき、隠れた内容のカバーには設定されたカバー関数が使われます。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import cosmos.clouds: *
#show: show-theorion

#let theorem = touying-reduce.with(theorem)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (theorem-counter,)),
)

== A Theorem

#theorem[
  First this. #pause
  Then this.
]
```

本文は最後の位置引数でなければなりません。その前の引数と名前付き引数は、そのまま関数に渡されるため、`#theorem(title: "Euclid")[..]` はそのまま動作します。これは、[Theorion](./theorion.md)と[ctheorems](./ctheorems.md) 2.xの環境、[Showybox](./showybox.md)のボックス、[Gentle Clues](./gentle-clues.md)の注記ボックスで使えます。

まずラッパーなしで関数を試してください。[Great Theorems](./great-theorems.md)や[Note-me](./note-me.md)のように、本文を `context` の中で組み立てないパッケージは、本文の中の `#pause` をそのまま受け付けます。

この単純なラッパーは、関数が引数、配列、リストを読み取る場合には役に立ちません。[Lovelace](./lovelace.md)と[Algol-code](./algol-code.md)はリストを読み取り、ラッパーを使うと行が失われたり、誤った位置に置かれたりします。[Tblr](./tblr.md)、[Lilaq](./lilaq.md)、[Timeliney](./timeliney.md)、[Algorithmic](./algorithmic.md)は、要素を個別の引数として受け取ります。これらにはreducerを使ってください。

## 少しずつ表示する

要素のリストから描画するパッケージは、要素をすべて受け取り、一度にすべてを描画します。**reducer**は、要素を `pause` ごとに切り分け、後の要素をカバーし、パッケージには描画すべきものだけを渡します。reducerを書くには、次の2つを用意します。

1. `reduce`：ユーザーが呼び出す関数で、`cetz.canvas` のようなものです。名前付き引数と、表示される要素が位置引数として渡されます。`{..}` ブロックとして書かれた要素は、1つの配列として届きます。
2. `cover`：隠された要素を1つ受け取り、同じ種類で、何も描画せず領域だけを保つものを返す関数です。`cetz.draw.hide.with(bounds: true)` のようなものです。

Touyingが対応を組み込んでいるパッケージの場合、またはバインディングを `touying-reducer-bindings` として公開している場合は、`touying-reduce` が残りを自動で行います。[CeTZ](./cetz.md)と[Fletcher](./fletcher.md)はこの方法で使えます。

```typst
#let cetz-canvas = touying-reduce.with(cetz)
```

そのほかのパッケージは、`touying-reducer` で手動でバインドできます。[Algol-code](./algol-code.md)や[Lovelace](./lovelace.md)のようにパッケージがリストを読み取る場合は、リストを1つの引数として書き、その項目の間に `#pause` を置きます。reducerは表示される部分を連結して、パッケージに渡します。

```typst
#let algol-code-algol = touying-reducer.with(
  reduce: (..args) => algol(..args.named(), args.pos().join()),
  cover: hide,
)

#algol-code-algol[
  + do something
  #pause
  + do more
]
```

要素を個別の引数として受け取るパッケージでは、それらが内容であれば `hide` がカバーになります。[Tblr](./tblr.md)のreducerは、1行で済みます。要素が個別の内容になっているからです。

```typst
#let tblr-tblr = touying-reducer.with(reduce: tblr, cover: hide)

#tblr-tblr(columns: 2, [A], [B], pause, [1], [2])
```

reducerには、内容を切り分け、必要な部分をカバーさせることもできます。内部では、reducerのパーサーが引数、配列、任意の深さの内容からアニメーションのマークを探し、カバーメソッドを適用した後の純粋な値を、パースされたときと同じ形で、指定されたreduce関数に渡します。

```typst
let space = [ ].func()
let text = [A].func()

#let tblr-tblr = touying-reducer.with(
  reduce: (..args) => {
    //内容の木構造を、単一の内容からなる整った配列に平坦化する
    //その際に空白を取り除き、カンマで分割し、最後に整える
    let parts = args.pos().first().children
      .filter(it=>it.func()!=space)
      .map(it=>{
        if it.func()==text {
          it.text.split(", ")
        } else {it}
      })
      .flatten()
      .filter(it=>it!="")
      .map(it => {
        if type(it)==str {it.trim(",")}
        else {it}
      })

    tblr(..args.named(), ..parts)
  }, 
  cover: (it)=>{
    if it.func() == space { return none }
    it.text.split(", ").map(hide).join(", ")
  }
)

#tblr-tblr(columns: 2, [A, B, #pause 1, 2])
```

カバーは、隠された部分がどう見えるかを決めます。`hide` は領域を保ちます。`_ => none` はその部分を省きますが、通常はアニメーションの間ずっとレイアウトがずれることを意味します。どのカバーメソッドが適用できるかは、パッケージによって異なります。

要素が内容ではなく、[Lilaq](./lilaq.md)、[CeTZ Plot](./cetz-plot.md)、[Timeliney](./timeliney.md)、[Algorithmic](./algorithmic.md)のように辞書や配列である場合、通常は `hide` は使えません。カバーは、要素を変更したコピーを返す必要があります（または、省くには空の配列を返します）。

```typst
#let lilaq-diagram = touying-reducer.with(
  reduce: lq.diagram,
  cover: item => item + (plot: (..) => none, label: none),
)
```

### 自作パッケージをTouyingに認識させる

パッケージを自分で書く場合は、そのモジュールの最上位に辞書 `touying-reducer-bindings` を公開してください。各項目は、モジュールを受け取り、Touyingが必要とする関数を返す関数です。

```typst
#let touying-reducer-bindings = (
  reduce: module => module.canvas,
  cover: module => module.hide,
)
```

すると、ユーザーは単に `touying-reduce.with(your-package)` と書くだけで済みます。

## rawブロックを1行ずつ表示する

rawブロックの中に `#pause` は書けません。`touying-raw` を使い、行の間に `// pause` というコメントを書きます。[Codly](./codly.md)や[Zebraw](./zebraw.md)のようなコードパッケージは、ブロックをいつもどおりに装飾します。
