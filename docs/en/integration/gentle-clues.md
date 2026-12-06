---
sidebar_position: 8
---

# Gentle Clues

[gentle-clues](https://github.com/jomaway/typst-gentle-clues) makes boxes like `#info`, `#tip`, `#warning` and `#task`.

To use `#pause`, `#uncover` and `#only` inside a clue, wrap the clue function once with `touying-reduce`. Do this for every clue you use that way. The task clue numbers its tasks, so its counter needs to be frozen on subslides, and its step needs to be announced to touying:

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

## Good to know

`task` steps its counter inside its own `context`, which touying cannot look into. Freezing the counter keeps the numbers the same on every subslide, and the announcement tells touying about the step, so the next slide goes on at the right number. Without the announcement the `gc-task-counter` cannot be properly frozen, e.g. the third task would show Task 1 on the last subslide. A clue without a counter, like `info`, needs only the wrapper.

