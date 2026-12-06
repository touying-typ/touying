---
sidebar_position: 9
---

# Gentle Clues

[gentle-clues](https://github.com/jomaway/typst-gentle-clues) makes boxes like `#info`, `#tip`, `#warning` and `#task`.

To use `#pause`, `#uncover` and `#only` inside a clue, wrap the clue function once with `touying-reduce`. Do this for every clue you use that way. The task clue numbers its tasks, so its counter is frozen, and its step is announced to touying:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#import "@preview/gentle-clues:1.3.1" as gc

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

`task` steps its counter inside its own `context`, which touying cannot look into. Freezing the counter keeps the numbers the same on every subslide, and the announcement tells touying about the step, so the next slide goes on at the right number. Without the announcement touying warns that `gc-task-counter` ends with another value in the dry run, and the third task shows Task 1 on the last subslide. A clue without a counter, like `info`, needs only the wrapper.

## Good to know

- A clue that is not wrapped fails with `Unsupported mark` when it has a `#pause` in its body. A clue is fine as a whole inside `#pause`, `#uncover` and `#only` without the wrapper.
- With the wrapper and the freeze, but without the announcement, the task numbers are wrong on the last subslide and the warning above appears. The minimal example is in `local/integration/gentle-clues/`.
- Arguments of the clue, like `title:`, go into the call as usual.
