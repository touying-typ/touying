---
sidebar_position: 8
---

# アニメーションにおけるカウンターと状態

`#pause` があるスライドは、サブスライドごとに1回レイアウトされます。そこにある図は、サブスライドのたびに1回数えられるため、1枚のスライドがFigure 1、次にFigure 2、次にFigure 3と表示してしまいます。Touyingはこれを防ぎます。カウンターを固定（freeze）し、すべてのサブスライドがスライドの開始時の番号から始まるようにします。

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
>>> #show: simple-theme
#slide[
  #figure(rect(width: 3cm), caption: [First])
  #pause
  #figure(rect(width: 3cm), caption: [Second])
]
```

最初のサブスライドはFigure 1を表示し、2番目のサブスライドはFigure 1とFigure 2を表示します。手作業で書くなら、Figure 1を2回描画し、その間でカウンターをリセットすることになります。Touyingがこれを代わりに行います。次のスライドに引き継がれるのは、最後のサブスライドが行った変更の結果です。つまり、最後のサブスライドに表示されない `only` 内の図は、それぞれのカウンターを進めません。

各スライドが始まる時点のカウンターの値を知るために、Touyingは最後のスライドの後ろで、すべてのスライドをもう一度、隠した状態でレイアウトします。この隠されたコピーを**ドライラン**と呼びます。アニメーションのない文書にはドライランがありません。

## 固定されるもの

デフォルトでは、Touyingは見出し、数式、画像と表の図、脚注のカウンターと、ctheoremsの状態を固定します。ほかの種類の図には、それ専用の項目が必要です。[設定](../settings.md)を参照してください。独自のカウンターと状態を固定するには、`frozen-counters` と `frozen-states` に列挙します。Theorionの場合は、その定理のカウンターを列挙します。

```typst
#show: simple-theme.with(config-common(
  frozen-counters: (counter("your-counter"), theorem-counter),
  frozen-states: (state("your-state", ()),),
))
```

自分で選んだパッケージについては、それが使うカウンターと状態を調べ、それらを列挙してください。[連携のページ](../../integration/reducer-bindings.md)では、いくつかのパッケージについてこれを示しています。定理、タスク、アルゴリズムに表示される番号がサブスライドで飛ぶ場合は、カウンターか状態がリストから漏れています。

注意：パッケージによっては、カウンターを自身の `context` の中で進めます。その場合、Touyingは警告を出し、[後述](#コンテキストが必要な変更を通知する)のとおりに変更を通知する必要があります。

`enable-frozen-states-and-counters: false` のスライドでは、何も固定されません。そこではカウンターは、通常のTypstと同じように、サブスライドごとに1回数えられます。

## 配布資料

配布資料は、`handout-subslides` が列挙するページだけを残したプレゼンテーションです。このような配布資料は通常、聴衆に配られます。配布資料の設定方法は[配布資料のドキュメント](handout.md)で詳しく説明しています。

配布資料はプレゼンテーションの見た目を保つことを目指すため、最後のサブスライドが表示されないスライドがあっても、後続のスライドはプレゼンテーションが終わった時点の値から始まります。これを実現するため、配布資料のドライランは、プレゼンテーション用のものより複雑です。

ドライランに最後のサブスライドが含まれない場合、ドライランはそのスライドの内容だけからそれを再生します。`context` の中で作られる数式、図、脚注（たとえば、パッケージの定理の本文にある数式や、脚注形式の文献引用の脚注）は、配布資料が表示しないサブスライドでは、`touying-notify-contextual-update` で変更を通知しない限り数えられません。

配布資料はドライランを最初のスライドから開始し、すべての値がそこから決まるようにします。最後のサブスライドが表示されないスライドは、追いつくためにレイアウトをもう1回余分に行う必要があります。Typstは5回で打ち切るため、プレゼンテーションで5回すべてを必要とする文書、たとえば脚注形式の文献引用がある文書は、配布資料ではそれ以上を必要とする可能性があり、その場合は収束しないことがあります。

**Theorionに固有の事項：** Theorionの `set-inherited-levels(i)` で `i>0` とすると、カウンターは見出しのレベルを利用します。ドライランでもTheorionのカウンターを正しく扱えるように、ドライランのコピーは、そのスライドのすべての見出しのコピーを `outlined: false` で保持し、Theorionがそれらを見つけられるようにします。目次に載る見出し（`outlined: true` の見出し）を読むアウトラインやテーマにはそれらは見えませんが、素の `query(heading)` には見えます。代わりに `query(touying-select-real(heading))` と書いてください。これはドライランより前にあるものだけを選択し、ドライランのない文書では `heading` と同じものを選択します。

## スライドや要素を再び表示する

`touying-recall` は、以前に表示したもの、つまりスライド全体、図、表などを再び表示します。これは過去を振り返るものです。スライドは最初のときと同じ見た目、同じ番号で表示され、終わると、再表示した分が数えられなかったかのように番号付けが続きます。

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
>>> #set math.equation(numbering: "(1)")
>>> #show: simple-theme
#slide[
  $ a = b $
  #pause
  $ c = d $
] <first>

#slide[Another slide: $ e = f $]

#touying-recall(<first>)

#slide[Back to normal: $ g = h $]
```

再表示されたスライドは数式 (1) と (2) を再び表示し、最後のスライドは、再表示がなかったかのように (4) になります。フッターのスライド番号は元のスライドの番号であり、再表示されたページは総数に数えられません。ただし、PDFのページ数には含まれます。

時間を遡る（巻き戻る）のは、**固定されたカウンターと状態だけ**であることに注意してください。再表示された内容が独自のカウンターや状態を表示する場合は、前述のとおり、`frozen-counters` または `frozen-states` に列挙してください。

再表示（`touying-recall`）は、すでに組版された結果を表示します。コードを再実行することはありません。新しい場所で、新しい番号で内容を再び描画したい場合は、`touying-render` を使います。

配布資料では、再表示されたスライドはプレゼンテーションと同じように動作します。再表示された要素は、元のページが配布資料に含まれている場合にのみ動作します。そうでない場合は `touying-render` を使ってください。

## 固定でできること

Touyingは、スライドから最後のサブスライドが行うことを取り出し、それを再生します。カウンターを進めたり、リセットしたり、数値に設定したり、`n => n * 2` のような関数で変更したりでき、書いたとおりに再生されます。状態は何でも保持できます。

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let exercise = counter("exercise")
#show: simple-theme.with(config-common(frozen-counters: (exercise,)))

#let exercise-box(body) = {
  exercise.step()
  block(stroke: 0.5pt, inset: 8pt)[*Exercise #context exercise.display().* #body]
}

#slide[
  #exercise-box[Solve it.]
  #pause
  #exercise-box[Solve it again.]
]

#slide[
  #exercise-box[The next number, on every subslide.]
  #pause
  A hint.
]
```

最後より前のサブスライドが行うことは、意図的に破棄されます。3つのサブスライドがあるスライドでは、`#only(1)[..]` や `#only(2)[..]` の中でカウンターを進めると、そこでは表示されますが、次のスライドには引き継がれません。最後のサブスライドが行うことは引き継がれます。`#only(3)[..]` のように最後のサブスライドだけにある更新も同様です。どの `only` の外にある更新もすべてのサブスライドで同じであり、したがって最後のサブスライドとともに1回引き継がれます。

## 発表者ノート

発表者ノートの中の数式、図、脚注は、スライドの番号を変えません。ノートは、それらの更新を自分で元に戻します。ノートの中で `counter.update` を直接書くことは、Touyingが元に戻せないためエラーになります。

## コンテキスト式内のカウンターと状態の更新

数式、図、脚注の要素の通常の使い方は、`context` の中でも使えます。たとえば、定理の本文や、内容と同じ幅のボックスなどです。Touyingは、それらのそれぞれをカウンターの更新として数えます。

Touyingは `context` ブロックの内部を簡単には調べられないため、すべてのカウンターの変更を観測できるわけではありません。その中に書いた、固定されたカウンターや状態への更新は、Touyingにとってブラックボックスです。次のスライドは、誤った状態とカウンターの値から始まってしまいます。

固定したいカウンターや状態の更新をコンテキストの中に書かずに済むなら、そうしてください。どうしてもコンテキストが必要な場合は、Touyingがカウンターを固定できるように、以下の手順に従う必要があります。

### 変更をコンテキストの外に保つ

関数は何かを読み取るために `context` を必要とすることがよくありますが、変更はその外に置いておけます。

```typst
#let box-counter = counter("box")
#let wide-box(body) = {
  box-counter.step() // コンテキストの外にあるので、Touyingに見える
  context {
    let width = measure(body).width
    block(width: width + 1em, body)
  }
}
```

### コンテキストが必要な変更を通知する

新しい値が `context` の読み取る内容に依存する場合、変更はその中になければなりません。たとえば、タスクのサイズ1センチメートルごとに1ポイントの価値があり、幅は `context` の中でしか分からないとします。`touying-notify-contextual-update` で変更を通知します。これは、引数なしで変更を返すクロージャを受け取ります。

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let points = counter("points")
#show: simple-theme.with(config-common(frozen-counters: (points,)))

#let task(body) = {
  touying-notify-contextual-update(() => {
    let height = calc.ceil(measure(body).width / 1cm)
    points.update(n => n + height)
  })
  context [#body is worth #points.get().first() Points.]
}

== Tasks
#task[A short task]
#pause
Something else.

== Total
Points so far: #context points.get().first()
#pause
Still the same: #context points.get().first()
```

2枚目のスライドの2つの行は、同じ値を表示します。通知がなければ、最初の行は正しい値を、2番目の行は0を表示します。Touyingは、最初のスライドがカウンターを変更したことを知らないからです。
この仕組みでは、Touyingがクエリや測定などを行えるようにコンテキストを提供し、その値を使って更新関数を書けるようにします。
ただし、`points.update(..)` の外側で必要なものを読み取る必要があります。Typst自身に直接渡されるクロージャの内部を、Touyingは再生できないからです。

### 位置に基づく更新

変更は、クロージャが文書内のどこにあるかにも依存できます。`here()` を使う場所では `touying-here()` を使います。クロージャはスライド内で1回、ドライランで1回実行されます。ドライランは文書の末尾にあるため、`here()` は文書の末尾になり、その前にある見出しのクエリはすべての見出しを見つけてしまいます。`touying-here()` は、スライド内では `here()` であり、ドライランでは、スライド内の通知の位置になるため、どちらの実行でも同じものが見つかります。`.before(..)` と `.after(..)` で、また `counter.at(..)` や `state.at(..)` で読み取るときに使ってください。

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let task = counter("task")
#show: simple-theme.with(config-common(frozen-counters: (task,)))

// タスクにはそのスライドと同じ番号が付くため、番号はクエリで見つける
#let task-box(body) = {
  touying-notify-contextual-update(() => {
    let slides = query(selector(heading.where(level: 2)).before(touying-here()))
    task.update(slides.len())
  })
  context [*Task #task.get().first().* #body]
}

== One
#task-box[First task]
#pause
More text.

== Two
#task-box[Second task]
#pause
More text.
```

素の `here()` では、この例はドライランでカウンターが別の値で終わるという警告を出します。
より一般的には、クエリはレイアウトされたサブスライドごとに、各要素のコピーを1つずつ見つけるため、スライド本文の要素はサブスライドごとに1回数えられることを知っておくべきです。このため、アニメーションする内容のラベルは重複が取り除かれ、静的な内容のラベルは最後のサブスライドにだけ付くように設定できます。見出しは特別で、Touyingはスライドごとに1回だけ作り、それを再度出力します。

### 何かを表示するコンテキスト内容、たとえばパッケージ由来のものを通知する

クロージャは変更のためだけのものです。`touying-notify-contextual-update()` に内容そのものを渡すには、コンテキストを使う内容をそのまま書き、その内容が行う変更の中身を `mirror:` に書きます。スライドは内容をこれまでどおり表示して実行し、Touyingはドライランでミラーを実行します。

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let points = counter("points")
#show: simple-theme.with(config-common(frozen-counters: (points,)))

#let task(body) = touying-notify-contextual-update(
  context {
    let height = calc.ceil(measure(body).height / 0.5cm)
    points.update(n => n + height)
    block(stroke: 0.5pt, inset: 8pt, body)
  },
  mirror: () => {
    let height = calc.ceil(measure(body).height / 0.5cm)
    points.update(n => n + height)
  },
)

== Tasks
#task[A short task]
#pause
Something else.

== Total
Points so far: #context points.get().first()
#pause
Still the same: #context points.get().first()
```

パッケージが自身の `context` の中ですでに行っている変更にも、同じ形式を使います。カウンターを正しく固定できるように、パッケージがそのカウンターや状態に対して行うことを、`mirror` で通知するだけです。

```typst
#touying-notify-contextual-update(
  package-box[A box],
  mirror: () => counter("box").update(n => n * 2 + 1),
)
```

## 再生と文書が同期していないとき

すべてのスライドの終わりに、Touyingは固定された各カウンターと状態を、ドライランが保持する値と比較します。異なる場合、変更が見えていなかったことになり、Touyingは警告します。

```
warning: [touying] on slide 1, counter("points") ends with (1,), but the dry run has (0,). Announce changes in a context with touying-notify-contextual-update.
```

変更を通知するか、`context` の外に出してください。Theorionやctheoremsのようなパッケージは、カウンターや状態を自身のコード内で変更します。Touyingはそれらの環境を把握しており、変更を再生するため、それらについての警告は、スライドではなくTouyingの側の不備です。報告してください。Touyingが効率的であるためには、修正が難しい、または不可能な既知のエッジケースの不備がいくつかあります。

## 不適切な場所でのカウンターと状態の更新

Touyingは、スライドの内容と文書の中の変更を見つけます。showルールの内部の更新は見えず、警告がそれを常に捉えるわけではありません。

```typst
show emph: it => { counter("x").step(); it }
```

`"chicago-notes"` スタイルのような脚注形式の文献引用が作る脚注は、参考文献がレイアウトされて初めて存在するため、ほかの脚注よりレイアウトが2回遅れます。Touyingは、直前のサブスライドが作った脚注の分をカウンターから差し引いて巻き戻すため、後のサブスライドでも番号は想定どおりになります。スライドが `counter(footnote)` 自体を、設定や `n => n * 2` で変更し、かつそのような文献引用を含むスライドの後に来る場合は、番号がTypstのデフォルトで許可されるより多くのレイアウトの回数を必要とすることがあります。その場合Typstは、文書が収束しなかったと警告します。

## 文書が収束しないとき

Typstは、何も変わらなくなるまで文書を再レイアウトします。最低2回、最大5回です。`#pause` がある文書はそのうち4回を使い、スライド本文の番号付き見出しや、文献引用の脚注といった一部の組み合わせでは5回すべてを使います。文書から読み取るクロージャはそれ以上を必要とする場合があり、その場合Typstは、文書が5回の試行内に収束しなかったと警告し、一部のサブスライドの番号が誤ります。クロージャ内での読み取りを減らすか、`touying-here()` を使ってクエリするか、変更を `context` の外に書いてください。可能であれば、複雑なことは避けてください。
