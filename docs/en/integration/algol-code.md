---
sidebar_position: 1
---

# Algol-code

[algol-code](https://github.com/TimotheAlbouy/algol-code) writes pseudocode from a plain Typst list and leaves the keywords and the styling to you.

To show the lines one by one, give `algol` to a reducer. Then you write the list as usual and put `#pause` where you want to stop. A line that has not come yet is hidden and keeps its room:

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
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

A reducer is needed because `algol` reads a whole list at once, so animation markers and functions are not seen. Using a simple reduce over `algol` does not work. Options of `algol`, like `box-stroke: none`, go into the call: `#algol-code-algol(box-stroke: none)[..]`.

## Good to know

Labelled lines `+ do something <line:first>` get labelled on the last subslide. On previous subslides touying renames it to `<line:first:touying-subslide-N>` for subslide N.
