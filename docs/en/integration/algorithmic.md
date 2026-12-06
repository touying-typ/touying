---
sidebar_position: 2
---

# Algorithmic

[algorithmic](https://github.com/typst-community/typst-algorithmic) typesets pseudocode with functions like `If`, `While` and `Assign`, and puts it in a numbered figure.

To show the lines one by one, give `algorithm-figure` to a reducer. You write every line as one argument and put `pause` between them. A line that has not come yet is left out. The numbers of the algorithms have to be frozen:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#import "@preview/algorithmic:1.0.7": *

#show: style-algorithm

#let algorithmic-algorithm-figure = touying-reducer.with(
  reduce: algorithm-figure,
  cover: _ => (),
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    frozen-counters: (counter(figure.where(kind: "algorithm")),),
  ),
)

== Binary Search

#algorithmic-algorithm-figure(
  "Binary Search",
  Assign[$l$][$1$],
  pause,
  Assign[$r$][$n$],
  pause,
  While($l <= r$, {
    Assign[$m$][$(l + r) / 2$]
    Return[$m$]
  }),
  pause,
  Return[*null*],
)

== The next slide

#algorithmic-algorithm-figure("Another one", Assign[$x$][$1$])
```

Every algorithm is a figure of the kind `"algorithm"`, and touying does not freeze that counter by itself. Without the freeze the algorithm gets a new number on every subslide: Algorithm 1, Algorithm 2, Algorithm 3. With it, the first slide shows Algorithm 1 on all its subslides and the next slide shows Algorithm 2. The figure grows downward as lines come, and its first line does not move. Options of `algorithm-figure`, like `supplement`, go into the call.

## Good to know

- The `pause` has to stand between the lines you give to the reducer. A `pause` inside a block, like the body of `While`, `If` or `Procedure`, fails with `Unsupported mark`.
- A `pause` inside a plain `algorithm-figure` fails with "cannot join array with content", and `touying-reduce.with(algorithm-figure)` fails with `Unsupported mark`. The minimal examples are in `local/integration/algorithmic/`.
- To reference a revealed algorithm, give the reducer a label: `algorithmic-algorithm-figure(label: "alg:search", ..)`. Then `@alg:search` finds the algorithm on the last subslide. A label written after the call, `#algorithmic-algorithm-figure(..)<alg:search>`, works the same.

## Keep the room of a hidden line

With `cover: _ => ()` the figure grows, and a slide with more content below it moves. To keep the room, hide the lines instead of dropping them. Their line numbers then show. This cover hides a line, and all the lines inside an `If` or a `While`:

```typst
#let hide-lines(item) = if type(item) == array {
  item.map(hide-lines)
} else if type(item) == dictionary {
  item + (body: hide-lines(item.body))
} else { hide(item) }

#let algorithmic-algorithm-figure = touying-reducer.with(
  reduce: algorithm-figure,
  cover: hide-lines,
)
```
