---
sidebar_position: 5
---

# CeTZ Plot

[cetz-plot](https://github.com/cetz-package/cetz-plot) draws plots, bar charts and more inside a [CeTZ](./cetz.md) canvas.

To show the series of a plot one by one, make a reducer that draws a canvas with the plot in it. The `plot.add(..)` calls go in one `{..}` block, and `pause` goes between them in an array, `(pause,)`. A series that has not come yet is not drawn, but the axes already have their final size, so nothing jumps when it appears:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#import "@preview/cetz:0.5.2"
#import "@preview/cetz-plot:0.1.4": plot

#let cetz-plot-plot = touying-reducer.with(
  reduce: (..args) => cetz.canvas(plot.plot(..args)),
  cover: item => (
    item.first() + (label: none, plot-stroke: (..) => (), plot-fill: (..) => ()),
  ),
)

#show: simple-theme.with(aspect-ratio: "16-9")

== A Plot

#cetz-plot-plot(size: (8, 5), x-tick-step: 1, y-tick-step: 1, {
  plot.add(((0, 0), (1, 1), (2, 4), (3, 9)), label: [Squares])
  (pause,)
  plot.add(((0, 0), (1, 2), (2, 4), (3, 6)), label: [Doubles], fill: true)
  (pause,)
  plot.add-hline(5)
})
```

A reducer is needed because `plot.plot` reads all its series at once, so a `pause` between them is not seen. The cover function empties what draws a series and its legend entry. Nothing has to be frozen, because a plot has no counter. The options of `plot.plot`, like `size`, go into the call.

## Good to know

- To reveal whole plots, or other canvas commands next to a plot, you do not need this reducer. Use `touying-reduce.with(cetz)` and put a `(pause,)` between the commands, as on the [CeTZ](./cetz.md) page.
- A `pause` between the `plot.add(..)` calls inside `plot.plot` in such a canvas fails with "Expected plot sub-command in plot body". `touying-reduce.with(plot.plot)` fails with "Incorrect type for body". The minimal examples are in `local/integration/cetz-plot/`.
- The cover above works for `plot.add`, `plot.add-bar`, `plot.add-hline` and `plot.add-fill-between`. A `plot.annotate(..)` is not hidden by it and shows from the start.
- cetz-plot needs cetz 0.5.0 or later for `touying-reduce.with(cetz)`. An older cetz does not tell touying its name.
- A `figure` keeps its caption after its body, so a `pause` in the body hides the caption until the body is complete. To show the caption from the first subslide, end the body with `#meanwhile`: `#figure(caption: [..])[ #cetz-plot-plot(..) #meanwhile ]`.
