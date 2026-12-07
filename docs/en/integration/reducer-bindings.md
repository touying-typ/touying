---
sidebar_position: 22
---

# Integrate Your Package

Touying has to know two things about a package, depending on what it does: how to show its content piece by piece, and which of its counters and states must stay the same on every subslide. A package that is only meant to draw one finished thing, and counts nothing, needs nothing. Look at what yours gives you:

| The package ... | What you need |
| --- | --- |
| counts things with its own counters or states, like theorems, tasks or algorithms | [frozen counters or states](#numbers-that-must-not-jump) |
| has a function with a body of content, like a theorem, a box or a clue, and you want `#pause` inside the body | [`touying-reduce` of the function](#a-function-with-a-body) |
| draws from a list of elements, like a diagram, a plot, a table or pseudocode, and you want to reveal the elements | [a reducer](#reveal-piece-by-piece) |
| shows code, and you want to reveal the lines | [`touying-raw`](#reveal-raw-line-by-line) |
| **EXTRA** updates states inside context | users need to copy that and announce it |

The pages of the packages in this folder show each of these for one package.

## Numbers that must not jump

A slide with a `#pause` is laid out once for every subslide, so a package that counts things counts them again on every subslide. A theorem that should be Theorem 1 becomes Theorem 3, then Theorem 5. Touying prevents that for equations, figures and footnotes. For a counter or state of a package, list it in `frozen-counters` or `frozen-states`:

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/great-theorems:0.1.2": *
#show: great-theorems-init

#let thm-counter = counter("thm")
#let theorem = mathblock(
  blocktitle: "Theorem", counter: thm-counter, numbering: "1",
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (thm-counter,)),
)

== Theorems

#theorem[One.]

#pause

#theorem[Two.]
```


### When touying warns

Some packages step their counter inside `context`, where touying cannot easily reproduce it. Then the numbers are still wrong after freezing, and touying warns that the counter ends with another value than expected. Wrap the function and tell touying what the hidden change is. This is how gentle-clues gets its task numbers right:

```typst
#import "@preview/gentle-clues:1.3.3" as gc

#let task(..args) = touying-notify-contextual-update(
  gc.task(..args),
  mirror: () => gc.gc-task-counter.step(),
)

// and in the config of your theme:
// config-common(frozen-counters: (gc.gc-task-counter,))
```

`touying-notify-contextual-update` takes the content of the package and a function `mirror` that makes the same state and counter updates. `mirror` gets no arguments, so if it needs to access content, it has to query for it. See [Counters and States in Animations](../tutorials/dynamic/freezing.md) for more details. If the function also needs a `#pause` in its body, hand this function to `touying-reduce`, as the [Gentle Clues](./gentle-clues.md) page does. The announcement goes inside, because `touying-notify-contextual-update` only takes content with a `context` in it, and `touying-reduce` gives none.

## A function with a body

A function like a theorem environment builds its body in a `context`, where a `#pause` cannot be discovered. `touying-reduce` of the function fixes that, and `#pause`, `#uncover` and `#only` work in its body. The configured cover function is used to cover hidden content when reducing content this way.

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import cosmos.clouds: *
#show: show-theorion

#let theorem = touying-reduce.with(theorem)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (theorem-counter,)),
)

== A Theorem

#theorem[
  First this. #pause
  Then this.
]
```

The body has to be the last positional argument. The arguments before it and the named arguments go to the function as they are, so `#theorem(title: "Euclid")[..]` works. This works for the environments of [Theorion](./theorion.md) and [ctheorems](./ctheorems.md) 2.x, for the boxes of [Showybox](./showybox.md) and for the clues of [Gentle Clues](./gentle-clues.md). 

Try the function without the wrapper first. A package that does not build its body in a `context`, like [Great Theorems](./great-theorems.md) and [Note-me](./note-me.md), takes a `#pause` in its body as it is.

This simple wrapper cannot help when the function reads arguments, arrays or lists. [Lovelace](./lovelace.md) and [Algol-code](./algol-code.md) read a list, and with the wrapper their lines are lost or misplaced. [Tblr](./tblr.md), [Lilaq](./lilaq.md), [Timeliney](./timeliney.md) and [Algorithmic](./algorithmic.md) take their pieces as separate arguments. Use a reducer for these.

## Reveal piece by piece

A package that draws from a list of elements takes them all and draws them at once. A **reducer** cuts the elements at every `pause`, covers the later ones and hands the package only what it should draw. Touying needs two things from you:

1. `reduce`: the function users call, like `cetz.canvas`. It gets your named arguments, and the visible elements as positional arguments. An element that is written as a `{..}` block arrives as one array.
2. `cover`: a function that gets one hidden element and returns something of the same kind that draws nothing and keeps its room, like `cetz.draw.hide.with(bounds: true)`.

If the package is known to touying, or exposes its bindings as `touying-reducer-bindings`, `touying-reduce` does the rest automatically. [CeTZ](./cetz.md) and [Fletcher](./fletcher.md) work like that:

```typst
#let cetz-canvas = touying-reduce.with(cetz)
```

Any other package can be bound by hand with `touying-reducer`. Where a package reads a list, like [Algol-code](./algol-code.md) and [Lovelace](./lovelace.md), you write the list as one argument and put `#pause` between its items. The reducer joins what is visible and hands it to the package:

```typst
#let algol-code-algol = touying-reducer.with(
  reduce: (..args) => algol(..args.named(), args.pos().join()),
  cover: hide,
)

#algol-code-algol[
  + do something
  #pause
  + do more
]
```

For a package that takes its elements as separate arguments, `hide` is the cover when they are content. The whole reducer for [Tblr](./tblr.md) can be one line, because its elements are separate content.

```typst
#let tblr-tblr = touying-reducer.with(reduce: tblr, cover: hide)

#tblr-tblr(columns: 2, [A], [B], pause, [1], [2])
```

The reducer can also be made to cut content and cover the necessary parts. Internally the parser of the reducer tries to find animation marks in arguments, arrays and content at any depth and passes the pure value after the cover method got applied back the way it came to be parsed by the supplied reduce function.

```typst
let space = [ ].func()
let text = [A].func()

#let tblr-tblr = touying-reducer.with(
  reduce: (..args) => {
    //flatten the content tree into a nice array of single content blobs
    //while removing spaces and splitting on commas and cleaning up in the end
    let parts = args.pos().first().children
      .filter(it=>it.func()!=space)
      .map(it=>{
        if it.func()==text {
          it.text.split(", ")
        } else {it}
      })
      .flatten()
      .filter(it=>it!="")
      .map(it => {
        if type(it)==str {it.trim(",")}
        else {it}
      })

    tblr(..args.named(), ..parts)
  }, 
  cover: (it)=>{
    if it.func() == space { return none }
    it.text.split(", ").map(hide).join(", ")
  }
)

#tblr-tblr(columns: 2, [A, B, #pause 1, 2])
```


The cover decides what the hidden part looks like. `hide` keeps the room. `_ => none` leaves the part out, which usually means layout shifts throughout the animation. What cover method is applicable depends on the package.

When the elements are not content but dictionaries or arrays, like those of [Lilaq](./lilaq.md), [CeTZ Plot](./cetz-plot.md), [Timeliney](./timeliney.md) and [Algorithmic](./algorithmic.md), `hide` usually does not work. The cover needs to return a changed copy of the element (or an empty array to leave it out). 

```typst
#let lilaq-diagram = touying-reducer.with(
  reduce: lq.diagram,
  cover: item => item + (plot: (..) => none, label: none),
)
```

### Make your own package known

If you write a package, expose a dictionary `touying-reducer-bindings` at the top level of its module. Each entry is a function that takes the module and returns the function touying needs:

```typst
#let touying-reducer-bindings = (
  reduce: module => module.canvas,
  cover: module => module.hide,
)
```

Users then simply write `touying-reduce.with(your-package)`. 

## Reveal raw line by line

A `#pause` cannot be written inside a raw block. Use `touying-raw` and a comment `// pause` between the lines. A code package like [Codly](./codly.md) or [Zebraw](./zebraw.md) styles the block as usual.

