---
sidebar_position: 8
---

# Gentle Clues

[gentle-clues](https://github.com/jomaway/typst-gentle-clues) 提供 `#info`、`#tip`、`#warning` 和 `#task` 等提示框。

若要在提示框内使用 `#pause`、`#uncover` 和 `#only`，请用 `touying-reduce` 把提示框函数包装一次。你以这种方式使用的每个提示框都需要这样做。task 提示框会给任务编号，因此它的计数器需要在子幻灯片之间冻结，并且它的递增需要告知 touying：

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

## 注意事项

`task` 在它自己的 `context` 中递增计数器，touying 无法看到其内部。冻结计数器可以让编号在每个子幻灯片上保持一致，而告知则让 touying 知道这次递增，这样下一张幻灯片才会从正确的编号继续。没有这次告知的话，`gc-task-counter` 无法被正确冻结，例如第三个任务在最后一个子幻灯片上会显示 Task 1。没有计数器的提示框（如 `info`）只需要包装器。
