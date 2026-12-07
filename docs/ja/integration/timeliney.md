---
sidebar_position: 19
---

# Timeliney

[Timeliney](https://github.com/pta2002/typst-timeliney) は、ガントチャートを描画します。

タスクを1つずつ表示するには、`timeliney.timeline` のreducerを作ります。コマンドは1つの `{..}` ブロックにまとめ、その間に配列 `(pause,)` として `pause` を置きます。まだ表示されていないタスクには名前もバーもありませんが、その行の領域は確保されたままなので、チャートは動きません。

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/timeliney:0.4.0"

#let timeliney-timeline = touying-reducer.with(
  reduce: timeliney.timeline,
  cover: item => {
    let hide-task(task) = task + (name: hide(task.name), lines: ())
    let command = item.first()
    (if command.type == "task" {
      hide-task(command)
    } else if command.type == "taskgroup" {
      command + (tasks: command.tasks.map(hide-task))
    } else if command.type == "milestone" {
      command + (body: hide(command.body))
    } else { command },)
  },
)

#show: simple-theme.with(aspect-ratio: "16-9")

== A Gantt Chart

#timeliney-timeline(show-grid: true, {
  import timeliney: *
  headerline(group(([Q1], 2), ([Q2], 2)))
  taskgroup(title: [Design], {
    task("Research", (0, 2))
    task("Draft", (1, 3))
  })
  (pause,)
  task("Prototype", (2, 4))
  (pause,)
  milestone(at: 4, align(center, [*Launch*]))
})
```

`show-grid` のような `timeline` のオプションは、呼び出しに渡します。まだtaskgroup自体をアニメーション化することはできません。入れ子のreducerによる対応が予定されています。

## 知っておくと便利なこと
- このカバー関数はヘッダー行をそのままにするため、`pause` の後に置かれていても、ヘッダー行は最初から表示されます。
