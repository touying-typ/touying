---
sidebar_position: 8
---

# Gentle Clues

[gentle-clues](https://github.com/jomaway/typst-gentle-clues) は、`#info`、`#tip`、`#warning`、`#task` などの注記ボックスを作成します。

注記ボックスの中で `#pause`、`#uncover`、`#only` を使うには、そのボックスの関数を `touying-reduce` で一度ラップします。この方法で使うボックスごとに行ってください。`task` のボックスはタスクに番号を付けるため、そのカウンターをサブスライド間で固定し、その更新をTouyingに通知する必要があります。

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#import "@preview/gentle-clues:1.3.3" as gc

#let info = touying-reduce.with(gc.info)

#let task = touying-reduce.with((..args) => {
  touying-notify-contextual-update(
    gc.task(..args),
    mirror: () => gc.gc-task-counter.step(),
  )
})

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (gc.gc-task-counter,)),
)

== A Clue

#info[First this. #pause Then this.]

== Tasks

#task[A first task]

#pause

#task[A second task]

== More Tasks

#task(title: "Third")[Numbered 3 on every subslide.]

#pause

Some text.
```

## 知っておくと便利なこと

`task` は自身の `context` の中でカウンターを進めますが、Touyingはその内部を調べられません。カウンターを固定すると、番号はすべてのサブスライドで同じになり、通知によってTouyingがその更新を把握するため、次のスライドは正しい番号から続きます。通知がなければ `gc-task-counter` を正しく固定できず、たとえば最後のサブスライドで3番目のタスクがTask 1と表示されます。`info` のようにカウンターを持たないボックスには、ラッパーだけで十分です。
