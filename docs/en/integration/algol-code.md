---
sidebar_position: 1
---

# Algol-code

[algol-code](https://github.com/TimotheAlbouy/algol-code) writes pseudocode from a plain Typst list and leaves the keywords and the styling to you.

To show the lines one by one, give `algol` to a reducer. Then you write the list as usual and put `#pause` where you want to stop. A line that has not come yet is hidden and keeps its room:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#import "@preview/algol-code:0.1.0": algol

#let algol-code-algol = touying-reducer.with(
  reduce: (..args) => algol(..args.named(), args.pos().join()),
  cover: hide,
)

#show: simple-theme.with(aspect-ratio: "16-9")

== Pseudocode

#algol-code-algol[
  + do something
  #pause
  + *while* still something to do
    + do even more
    #pause
    + and more
  #pause
  + *end*
]
```

A reducer is needed because `algol` reads a whole list at once, so a `#pause` inside the list is not seen. Nothing has to be frozen. The line counters of algol start again at 1 in every block, so the numbers are right on every subslide and on the next slide. Options of `algol`, like `box-stroke: none`, go into the call: `#algol-code-algol(box-stroke: none)[..]`.

## Good to know

- A hidden part can show a line number. On the first subslide of the example the number 2 of the hidden rest is visible.
- `#algol[ + a #pause + b ]` fails with `Unsupported mark`. The same holds for `touying-reduce.with(algol)`: it compiles, but the line numbers sit half a line too low and the box is as wide as the slide until the last subslide. The cause is that `touying-reduce` hands the function the body after cutting and covering it. Before the last subslide that body is no longer a plain list, because the covered part sits in a `context`, and `algol` does not number and size such a body right. Use the reducer above. The minimal example is in `local/integration/algol-code/`.
- A label on a line, like `+ do something <line:first>`, is on the last subslide, and before it touying renames it to `<line:first:touying-subslide-N>` for the subslide N. So `@line:first` finds the line on the last subslide.
