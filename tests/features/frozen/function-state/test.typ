// A state can hold a function, like a hook that every slide wraps one more layer
// around: `hook.update(f => x => f(x) + 1)`. A function is a value like any other
// one, so what a subslide starts with has to be the function the slide started
// with, never the result of calling it on the value the state holds. The first
// state adds one for every slide that wrapped it, so it tells how often the
// slides did. The second holds a dictionary with a function in it, and the third
// a function that is replaced, so it does not depend on what was in it before.
//
// Every slide has three subslides, writes down what the functions give where it
// starts, and wraps them once. A function that was wrapped on every subslide, or
// that was not set back, is a wrong number.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#let hook = state("hook", x => x)
#let table = state("table", (run: x => x, calls: 0))
#let swap = state("swap", x => x)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    frozen-states: (hook, table, swap),
    reset-footnote-number-per-slide: false,
  ),
)

#let wrap-hook() = {
  hook.update(f => x => f(x) + 1)
  table.update(t => (run: x => (t.run)(x) + 10, calls: t.calls + 1))
  // A function that does not use the old one.
  swap.update(_ => x => x * 100)
}

#let record-hooks(slide) = context {
  build-record(slide, hook.get()(0), group: "hook")
  let t = table.get()
  build-record(slide, (t.run)(0), group: "table-run")
  build-record(slide, t.calls, group: "table-calls")
  build-record(slide, swap.get()(slide), group: "swap")
}

#let rows = 5
#for slide in range(rows) {
  [== Slide #slide]
  record-hooks(slide)
  wrap-hook()
  pause
  [Second]
  pause
  [Third]
}

#check-records(slide => slide, (3,) * rows, group: "hook")
#check-records(slide => slide * 10, (3,) * rows, group: "table-run")
#check-records(slide => slide, (3,) * rows, group: "table-calls")
#check-records(slide => slide * 100, (3,) * rows, group: "swap")
