---
sidebar_position: 8
---

# Counters and States in Animations

A slide with a `#pause` is laid out once for every subslide. A figure on it would be counted once for every subslide, so one slide would show Figure 1, then Figure 2, then Figure 3. Touying prevents that. It freezes the counters, so that every subslide starts from the numbers the slide began with.

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
>>> #show: simple-theme
#slide[
  #figure(rect(width: 3cm), caption: [First])
  #pause
  #figure(rect(width: 3cm), caption: [Second])
]
```

The first subslide shows Figure 1, and the second shows Figure 1 and Figure 2. Written by hand, you would draw Figure 1 twice and reset the counter in between. Touying does that for you. The effect the next slide sees is what the last subslide did. This means that figures inside `only` don't step their respective counter if they are not shown on the last subslide.

To know what a slide started with, touying lays all the slides out once more, hidden, behind the last slide. This hidden copy is called the **dry run**. A deck without animation has no dry run.

## What is frozen

By default touying freezes the counters of headings, equations, image and table figures, and footnotes, and the states of ctheorems. A figure of another kind needs its own entry, see [Settings](../settings.md). To freeze your own counters and states, list them in `frozen-counters` and `frozen-states`. For Theorion, list its theorem counter:

```typst
#show: simple-theme.with(config-common(
  frozen-counters: (counter("your-counter"), theorem-counter),
  frozen-states: (state("your-state", ()),),
))
```

For a package of your own choice, find out which counters and states it uses, and list those. The [integration pages](../../integration/reducer-bindings.md) show this for several packages. If the numbers printed for its theorems, tasks or algorithms jump on the subslides, a counter or state is missing from the lists. 

Note: Some packages step their counter inside their own `context`. Touying then warns, and you need to announce the change as described [below](#announce-a-change-that-needs-the-context).

On a slide with `enable-frozen-states-and-counters: false` nothing is frozen. There the counters count once per subslide, as in plain Typst.

## Handouts

A handout is the presentation with only the pages that `handout-subslides` list. Such a handout is typically given to the audience. How you can configure handouts is detailed in the [Handout Docs](handout.md). 

Since handouts aim to keep the presentation visual intact, a slide whose last subslide is not shown makes the later slides start from where the presentation leaves them anyway. To achieve this the handout dry-run is more complex than the one used for presentations.

If the dry run does not have the last subslide in the document, it replays it from the content of the slide alone. An equation, a figure or a footnote that a `context` makes, like the equation in the body of a theorem of a package, or the footnote of a note-style citation, is not counted in a subslide that the handout does not show, unless the change is announced with `touying-notify-contextual-update`. 

A handout starts the dry run at its first slide, so that all its values come from it, and a slide whose last subslide is not shown costs one more layout pass for the catch-up. Typst stops after five, so a deck that needs all five in a presentation, like one with note-style citations, can need more as a handout and then possibly not converge.

**Theorion Specifics:** With theorion's `set-inherited-levels(i)` with `i>0`, the counters utilize the heading levels. To allow the dry-run to still manage theorion's counters properly the dry-run copy holds a copy of every heading of its slides, with `outlined: false`, so that Theorion finds them. An outline or a theme that reads the outlined headings does not see them, but a plain `query(heading)` does. Write `query(touying-select-real(heading))` instead: it selects only what comes before the dry-run, and in a deck without one it selects the same as `heading`.

## Showing a slide or an element again

`touying-recall` shows something again that you showed before: a whole slide, a figure, a table. It is a look into the past. The slide looks the way it looked the first time, with the same numbers, and when it is over, the numbering goes on as if nothing had been reprinted.

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
>>> #set math.equation(numbering: "(1)")
>>> #show: simple-theme
#slide[
  $ a = b $
  #pause
  $ c = d $
] <first>

#slide[Another slide: $ e = f $]

#touying-recall(<first>)

#slide[Back to normal: $ g = h $]
```

The recalled slide shows equations (1) and (2) again, and the last slide has (4), as if the recall had not happened. The slide number in the footer is the number of the original slide, and the recalled pages are not counted in the total. They do count in terms of pages.

Note that **only frozen counters and states** go back in time. If recalled content shows a counter or a state of your own, list it in `frozen-counters` or `frozen-states` as described above.

A recall shows what was printed. It does not run the code again. If you want content to be rendered again at a new place, with new numbers, use `touying-render`.

In a handout, a recalled slide works as in the presentation. A recalled element only works if the page of the original is in the handout. Otherwise use `touying-render`.

## Convenience of Freezing

Touying takes from a slide what its last subslide does, and replays that. You can step a counter, reset it, set it to a number or change it with a function like `n => n * 2`, and it is replayed as you wrote it. A state may hold anything.

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let exercise = counter("exercise")
#show: simple-theme.with(config-common(frozen-counters: (exercise,)))

#let exercise-box(body) = {
  exercise.step()
  block(stroke: 0.5pt, inset: 8pt)[*Exercise #context exercise.display().* #body]
}

#slide[
  #exercise-box[Solve it.]
  #pause
  #exercise-box[Solve it again.]
]

#slide[
  #exercise-box[The next number, on every subslide.]
  #pause
  A hint.
]
```

What the subslides before the last one do is dropped on purpose. On a slide with three subslides, a step inside `#only(1)[..]` or `#only(2)[..]` is shown there and is not carried on to the next slide. What the last subslide does is carried, even a step that only the last subslide has, like `#only(3)[..]`. A step outside of any `only` is the same on every subslide, and is thus carried once with the last subslide.

## Speaker Notes

Equations, figures and footnotes in a speaker note do not change the numbers of your slides. The note takes back their steps itself. Manual `counter.update`s are not allowed since touying cannot easily restore them.

## Counters and State Updates in Context Expressions

Normal usage of equation, figure and footnote elements works, even inside a `context`, like the body of a theorem or a box that is as wide as its content. Touying counts each one as a counter step.

Touying cannot look inside a `context` block easily, so not all counter changes can be observed. An update to a frozen counter or state that you write inside one is a black box to touying. The next slide would start from the wrong states and counter values. 

If you can avoid writing state and counter updates of those you want to freeze inside context do so. If you really need context you have to follow the procedures below to still allow touying to freeze the counters.

### Try keeping the change outside of the context

A function often needs a `context` to read something, and the change can stay outside of it:

```typst
#let box-counter = counter("box")
#let wide-box(body) = {
  box-counter.step() // outside of the context, so touying sees it
  context {
    let width = measure(body).width
    block(width: width + 1em, body)
  }
}
```

### Announce a change that needs the context

If the new value depends on what the `context` reads, the change has to be in it. Say a task is worth one point for every centimetre of its size, and the width is only known inside a `context`. Announce the change with `touying-notify-contextual-update`. It takes a closure without arguments that returns the change:

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let points = counter("points")
#show: simple-theme.with(config-common(frozen-counters: (points,)))

#let task(body) = {
  touying-notify-contextual-update(() => {
    let height = calc.ceil(measure(body).width / 1cm)
    points.update(n => n + height)
  })
  context [#body is worth #points.get().first() Points.]
}

== Tasks
#task[A short task]
#pause
Something else.

== Total
Points so far: #context points.get().first()
#pause
Still the same: #context points.get().first()
```

Both lines of the second slide show the same. Without the announcement, the first would show the right value and the second 0: touying would not know that the first slide changed the counter. 
The way this works is that touying provides the context for you so you can query and measure, and do other things and use those values to write your update function.
But you MUST read what you need outside of `points.update(..)`, because touying cannot replay the inside of a closure that goes directly to typst itself.

### Location Based Updates

The change can also depend on where the closure stands in the document. Use `touying-here()` where you would use `here()`. The closure runs once in the slide and once in the dry run, and since the dry run is at the end of the document, `here()` would be the end of the document, so a query for the headings before it would find all of them. `touying-here()` is `here()` in the slide, and in the dry run it is the place of the announcement in the slide, so both runs find the same. Use it in `.before(..)` and `.after(..)`, and when you read with `counter.at(..)` or `state.at(..)`:

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let task = counter("task")
#show: simple-theme.with(config-common(frozen-counters: (task,)))

// A task is numbered like its slide, so the number is found by a query.
#let task-box(body) = {
  touying-notify-contextual-update(() => {
    let slides = query(selector(heading.where(level: 2)).before(touying-here()))
    task.update(slides.len())
  })
  context [*Task #task.get().first().* #body]
}

== One
#task-box[First task]
#pause
More text.

== Two
#task-box[Second task]
#pause
More text.
```

With a plain `here()` this example would warn that the counter ends with another value in the dry run. 
More generally you should know that a query finds one copy of every element for each subslide that it was laid out in, so an element in the slide body counts once per subslide, this is why animated contents labels are deduplicated and static content can be set to only get labelled on the last subslide. Headings are special, touying creates them once per slide and just reprints them.

### Announce contextual content that shows something, e.g. comes from a package

The closure is only for the change. To inject content via `touying-notify-contextual-update()`, you write the contextual content and detail what the change is with `mirror:`. The slide shows and runs the content as before, and touying runs the mirror in the dry run:

```example
>>> #import "@preview/touying:0.8.1": *
>>> #import themes.simple: *
#let points = counter("points")
#show: simple-theme.with(config-common(frozen-counters: (points,)))

#let task(body) = touying-notify-contextual-update(
  context {
    let height = calc.ceil(measure(body).height / 0.5cm)
    points.update(n => n + height)
    block(stroke: 0.5pt, inset: 8pt, body)
  },
  mirror: () => {
    let height = calc.ceil(measure(body).height / 0.5cm)
    points.update(n => n + height)
  },
)

== Tasks
#task[A short task]
#pause
Something else.

== Total
Points so far: #context points.get().first()
#pause
Still the same: #context points.get().first()
```

The same form is for a change that a package makes inside its own `context` already. Simply announce what it does to its counters and states via `mirror` to allow proper freezing of the counter.

```typst
#touying-notify-contextual-update(
  package-box[A box],
  mirror: () => counter("box").update(n => n * 2 + 1),
)
```

## When the replay and document are out of sync

At the end of every slide touying compares each frozen counter and state with what the dry run holds. If they differ, a change was not seen, and touying warns:

```
warning: [touying] on slide 1, counter("points") ends with (1,), but the dry run has (0,). Announce changes in a context with touying-notify-contextual-update.
```

Announce the change or move it out of the `context`. Packages like Theorion and ctheorems change counters and states inside their own code. Touying knows their environments and replays what they change, so a warning for one of those is a gap in touying and not in your slide. Please report it. There are a few known edge case gaps which are hard or impossible to fix if touying is to be efficient.

## Counters and State Updates in Bad Locations

Touying finds changes in the content of a slide and in the document. It does not see an update inside a show rule, and the warning does not always catch them:

```typst
show emph: it => { counter("x").step(); it }
```

The footnotes that note-style citations make, like the style `"chicago-notes"`, only exist once the bibliography is laid out, two layout passes later than other footnotes. Touying rewinds the footnote counter on later subslides by taking back the footnotes that the subslide before made, so they number as expected. If a slide changes `counter(footnote)` itself, with a set or an `n => n * 2`, and comes after a slide with such a citation, the numbers can need more layout passes than Typst allows by default. Typst then warns that the document did not converge.

## When the document does not settle

Typst lays the document out again until nothing changes, minimum two times, but at most five times. A deck with a `#pause` uses four of them, and a few combinations, like numbered headings in the body of a slide or footnotes from citations, use all five. A closure that reads from the document can need more, and then Typst warns that the document did not converge within five attempts, and the numbers on some subslides are wrong. Read less in the closure, use a query with `touying-here()`, or write the change outside of the `context`. Try to avoid complicated things if possible.
