---
sidebar_position: 13
---

# Lovelace

[Lovelace](https://github.com/andreasKroepelin/lovelace) writes pseudocode from a nested list. Each item is a line, the nesting is the indentation, and the keywords are yours.

To show the lines one by one, give `pseudocode-list` to a reducer. Then you write the list as usual and put `#pause` where you want to stop. A line that has not come yet is left out:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#import "@preview/lovelace:0.3.1": *

#let lovelace-pseudocode-list = touying-reducer.with(
  reduce: (..args) => pseudocode-list(..args.named(), args.pos().join()),
  cover: _ => none,
)

#show: simple-theme.with(aspect-ratio: "16-9")

== Pseudocode

#lovelace-pseudocode-list(line-numbering: "1.")[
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

A reducer is needed because `pseudocode-list` reads a whole list at once, so a `#pause` inside the list is not seen. Nothing has to be frozen. Every list is numbered from 1, so the numbers are right on every subslide and on the next slide. The list grows downward as lines come, and the first line does not move. Options of `pseudocode-list`, like `line-numbering`, go into the call.

## Good to know

- `#pseudocode-list[ + a #pause + b ]` fails with `Unsupported mark`.
- `touying-reduce.with(pseudocode-list)` does not work. It compiles, but the list is empty on every subslide before the last one. The cause is that `touying-reduce` hands the function the body after cutting and covering it. Before the last subslide that body is no longer a plain list, because the covered part sits in a `context`, and `pseudocode-list` silently draws nothing for a body that is not a plain list. Use the reducer above. The minimal examples are in `local/integration/lovelace/`.
- Do not use `cover: hide` here, although it is the first thing to try. Lovelace then counts the hidden part as one numbered line, the numbers of the hidden lines show, and the whole list moves down the page until the last subslide.
- A label on a line, made with `line-label`, fails with "label occurs multiple times", because every subslide draws the line again. Lovelace keeps the label in a value of its own, which touying cannot rename. See "Reference a line" below.

## Reference a line

Write a small function that gives `line-label` a different name before the last subslide, so that the label occurs once. It gets the slide `self` through `touying-fn-wrapper`:

```typst
#let step-label(name) = touying-fn-wrapper(
  (self: none, name) => line-label(
    if self.subslide == self.at("repeat", default: self.subslide) { name } else {
      label(str(name) + ":touying-subslide-" + str(self.subslide))
    },
  ),
  name,
)

#lovelace-pseudocode-list[
  + do something #step-label(<first>)
  #pause
  + do more
]

See line @first.
```

`@first` finds the line on the last subslide.
