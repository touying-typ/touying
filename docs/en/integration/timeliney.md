---
sidebar_position: 20
---

# Timeliney

[Timeliney](https://github.com/pta2002/typst-timeliney) draws Gantt charts.

To show the tasks one by one, make a reducer for `timeliney.timeline`. The commands go in one `{..}` block, and `pause` goes between them in an array, `(pause,)`. A task that has not come yet has no name and no bar, but its row keeps its room, so the chart does not move:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#import "@preview/timeliney:0.4.0"

#let hide-task(task) = task + (name: hide(task.name), lines: ())

#let timeliney-timeline = touying-reducer.with(
  reduce: timeliney.timeline,
  cover: item => {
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

A reducer is needed because `timeline` reads all its commands at once, so a `pause` between them is not seen. The cover function changes the commands, because Timeliney draws them itself and has no way to hide one. Nothing has to be frozen, because a chart has no counter or state. The options of `timeline`, like `show-grid`, go into the call.

## Good to know

- `touying-reduce.with(timeliney.timeline)` fails with "metadata does not have field type". Use the reducer above. The minimal example is in `local/integration/timeliney/`.
- A `pause` has to stand between the commands you give to the reducer. Inside a `taskgroup` it fails with `metadata does not have field "lines"`.
- The cover function leaves the header line alone, so it shows from the start, also when it comes after a `pause`.
