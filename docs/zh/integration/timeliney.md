---
sidebar_position: 19
---

# Timeliney

[Timeliney](https://github.com/pta2002/typst-timeliney) 用于绘制甘特图。

若要逐个显示任务，请为 `timeliney.timeline` 创建一个 reducer。各条命令放在同一个 `{..}` 块中，`pause` 以数组 `(pause,)` 的形式放在它们之间。尚未出现的任务既没有名称也没有条形，但它所在的行仍保留其空间，因此图表不会移动：

```example
#import "@preview/touying:0.8.0": *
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

`timeline` 的选项（如 `show-grid`）写在调用中。目前还无法为 taskgroup 本身添加动画，计划通过嵌套的 reducer 来支持。

## 注意事项

- 这个 cover 函数不会处理表头行，因此表头行从一开始就显示，即使它位于某个 `pause` 之后也是如此。
