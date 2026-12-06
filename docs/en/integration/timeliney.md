---
sidebar_position: 19
---

# Timeliney

[Timeliney](https://github.com/pta2002/typst-timeliney) draws Gantt charts.

To show the tasks one by one, make a reducer for `timeliney.timeline`. The commands go in one `{..}` block, and `pause` goes between them in an array, `(pause,)`. A task that has not come yet has no name and no bar, but its row keeps its room, so the chart does not move:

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

The options of `timeline`, like `show-grid`, go into the call. You cannot animate taskgroups itself yet, support is planned via nested reducers.

## Good to know
- The cover function leaves the header line alone, so it shows from the start, also when it comes after a `pause`.
