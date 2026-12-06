---
sidebar_position: 8
---

# Counters and States in Animations

A slide with a `#pause` is laid out once for every subslide. A figure on it would be numbered once for every subslide, so one slide would show Figure 1, then Figure 2, then Figure 3. Touying prevents that. It freezes the counters, so that every subslide starts from the numbers the slide began with.

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme
#slide[
  #figure(rect(width: 3cm), caption: [First])
  #pause
  #figure(rect(width: 3cm), caption: [Second])
]
```

The first subslide shows Figure 1, and the second shows Figure 1 and Figure 2. Written by hand, you would draw Figure 1 twice and reset the counter in between. Touying does that for you.

To know what a slide started with, touying lays all the slides out once more, hidden, behind the last slide. This hidden copy is called the **dry run**. A deck without animation has no dry run.

## What is frozen

By default touying freezes the counters of headings, equations, image and table figures, and footnotes, and the states of ctheorems. A figure of another kind needs its own entry, see [Settings](../settings.md). To freeze your own counters and states, list them in `frozen-counters` and `frozen-states`. For Theorion, list its theorem counter:

```typst
#show: simple-theme.with(config-common(
  frozen-counters: (counter("your-counter"), theorem-counter),
  frozen-states: (state("your-state", ()),),
))
```

For a package of your own choice, find out which counters and states it uses, and list those. If the numbers of its theorems, tasks or algorithms jump on the subslides, a counter is missing from the list. Some packages step their counter inside their own `context`. Touying then warns, and you announce the change as described [below](#when-you-have-to-announce-a-change). The [integration pages](../../integration/reducer-bindings.md) show this for several packages.

The header and the footer of a page belong to its slide, and so does the panel of the speaker notes. A theme that shows the title of the slide in the header, with a citation in it, makes a footnote there, and that footnote has the same number on every subslide. `reset-footnote-number-per-slide` restarts the footnotes before the header of the first page of a slide, so a footnote in the header is the first of the slide. A slide that runs onto a second page keeps counting there. One difference remains: the headings of a slide come after the header of its first subslide but before the header of the later ones, so a header that reads `counter(heading)` itself shows the number of the slide's heading only from the second subslide on. `utils.display-current-heading` reads the number at the heading and shows the same on every subslide.

On a slide with `enable-frozen-states-and-counters: false` nothing is frozen. There the counters count once per subslide, as in plain Typst.

## Handouts

A handout is the presentation with the pages that `handout-subslides` does not select taken out, and every page that stays shows what the same page of the presentation shows: the same equation numbers, figure numbers, footnote numbers, heading numbers and the same values of your own counters and states. That holds for the default, the last subslide of every slide, as well as for the first one, for any other selection and for a slide that shows several pages.

A page that is shown starts from the value its slide started with, like a later subslide of the presentation. A slide whose last subslide is not shown makes the later slides start from where the presentation leaves them anyway: behind its last shown page the handout sets the frozen items to what the dry run holds at the end of the slide, which is what the last subslide of the presentation leaves them with.

The dry run does not have the last subslide in the document then, so it replays it from the content of the slide alone. An equation, a figure or a footnote that a `context` makes, like the equation in the body of a theorem of a package, or the footnote of a note-style citation, is not counted in a subslide that the handout does not show, unless the change is announced with `touying-notify-contextual-update`.

A slide recalled with other subslides than the handout shows keeps the right values behind it, but its own pages show the numbers of the pages the handout shows.

A handout starts the dry run at its first slide, so that all its values come from it, and a slide whose last subslide is not shown costs one more layout pass for the catch-up. Typst stops after five, so a deck that needs all five in a presentation, like one with note-style citations, can need more as a handout and then does not converge.

**Theorion Specifics:** Theorion works a number out from the headings before it, when its counter takes levels from them. Then the dry-run copy holds a copy of every heading of its slides, with `outlined: false`, so that Theorion finds them. An outline or a theme that reads the outlined headings does not see them, but a plain `query(heading)` does. Write `query(touying-select-real(heading))` instead: it selects only what comes before the dry-run, and in a deck without one it selects the same as `heading`. With theorion's `set-inherited-levels(0)` there are no copies and thus no headings copied into the dry-run. Set `set-inherited-levels` once for the document or between slides. Changing it inside a slide is not supported.

## Showing a slide or an element again

`touying-recall` shows something again that you showed before: a whole slide, a figure, a table. It is a look into the past. The slide looks the way it looked the first time, with the same numbers, and when it is over, the numbering goes on as if nothing had been shown again.

```example
>>> #import "@preview/touying:0.8.0": *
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

The recalled slide shows (1) and (2) again, and the last slide has (4), as if the recall had not happened. The slide number in the footer is the number of the original slide, and the recalled pages are not counted in the total.

Only frozen counters and states go back in time. If recalled content shows a counter or a state of your own, list it in `frozen-counters` or `frozen-states` as described above.

A recall shows what was printed. It does not run the code again. If you want content to be made again at a new place, with new numbers, use `touying-render`.

In a handout, a recalled slide works as in the presentation. A recalled figure or other element only works if the page of the original is in the handout. Otherwise use `touying-render`.

## What you do not have to think about

Touying takes from a slide what its last subslide does, and replays that. You can step a counter, reset it, set it to a number or change it with a function like `n => n * 2`, and it is replayed as you wrote it. A state may hold anything.

```example
>>> #import "@preview/touying:0.8.0": *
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

The first slide has Exercise 1 and Exercise 2, and the second slide has Exercise 3 on both of its subslides. Reading a counter with `context exercise.display()` changes nothing, it does not step or update the counter, so it needs no care.

What the subslides before the last one do is dropped on purpose. On a slide with three subslides, a step inside `#only(1)[..]` or `#only(2)[..]` is shown there and is not carried on to the next slide. What the last subslide does is carried, even a step that only the last subslide has, like `#only(3)[..]`. A step outside of any `only` is the same on every subslide, and is carried once.

## Equations, figures and footnotes, also inside a context

Normal usage of equations, figures and footnotes works, also inside a `context`, like the body of a theorem or a box that is as wide as its content. Touying counts them in the real document, each one as a single step.

Every element steps its counter where it stands, so a reset or a set to a number before or after it works as written, whether the slide shows the element or a `context` makes it.

Equations, figures and footnotes in a speaker note do not change the numbers of your slides. The note takes back their steps itself.

## When you have to announce a change

Touying cannot look inside a `context` block, so not all counter changes can be observed. A change to a frozen counter or state that you write inside one is not seen, and the next slide starts from the wrong number.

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
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#let points = counter("points")
#show: simple-theme.with(config-common(frozen-counters: (points,)))

#let task(body) = {
  touying-notify-contextual-update(() => {
    let height = calc.ceil(measure(body).width / 1cm)
    points.update(n => n + height)
  })
  context body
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
But you MUST read what you need outside of `points.update(..)`, as Typst calls its function without a `context`.

### Ask for the place of the announcement with touying-here

The change can also depend on where the closure stands in the document. Use `touying-here()` where you would use `here()`. The closure runs once in the slide and once in the dry run, and since the dry run is at the end of the document, `here()` would be the end of the document, so a query for the headings before it would find all of them. `touying-here()` is `here()` in the slide, and in the dry run it is the place of the announcement in the slide, so both runs find the same. Use it in `.before(..)` and `.after(..)`, and when you read with `counter.at(..)` or `state.at(..)`:

```example
>>> #import "@preview/touying:0.8.0": *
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

With a plain `here()` this example would warn that the counter ends with another value in the dry run. Generally you should know that a query finds one copy of every element for each subslide that it was laid out in, so an element in the slide body counts once per subslide. Headings are special, touying makes them once per slide.

### Announce content that shows something or comes from a package

The closure is only for the change. It runs in the slide and again in the dry run, and what it returns besides the change is dropped there. If the same `context` also shows something, like a box or the number, do not return that from the closure. Write the `context` once, the way you would without touying, with its change inside. Then announce the content and say what the change is with `mirror:`. The slide shows and runs the content as before, and touying runs the mirror in the dry run:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#let points = counter("points")
#show: simple-theme.with(config-common(frozen-counters: (points,)))

#let task(body) = touying-notify-contextual-update(
  context {
    let height = calc.ceil(measure(body).height / 1cm)
    points.update(n => n + height)
    block(stroke: 0.5pt, inset: 8pt, body)
  },
  mirror: () => {
    let height = calc.ceil(measure(body).height / 1cm)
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

The same form is for a change that a package makes inside its own `context`, which you cannot move into a closure:

```typst
#touying-notify-contextual-update(
  package-box[A box],
  mirror: () => counter("box").update(n => n * 2 + 1),
)
```

The mirror gives only the change that is hidden in the `context`. A change that the content makes in plain view is replayed on its own. The content has to hold a `context`: without one nothing is hidden from touying, and you write it as plain content instead.

### Rules for announcements

- Every `context` that changes a frozen counter or state has one announcement, and a `context` without one changes none.
- The closure, or the mirror, takes no argument and returns the change, like `() => task.update(5)`. It returns only changes to counters and states. You may query inside it because touying provides the context for you.
- Do not read the item the closure changes, as in `() => c.update(c.get().first() + 1)`. The dry run does not know what the slides before it started with, so the numbers are wrong. Write `c.update(n => n + 1)`.

## What the warning means

At the end of every slide touying compares each frozen counter and state with what the dry run holds. If they differ, a change was not seen, and touying warns:

```
warning: [touying] on slide 1, counter("points") ends with (1,), but the dry run has (0,). announce changes in a context with touying-notify-contextual-update.
```

Announce the change or move it out of the `context`. Packages like Theorion and ctheorems change counters and states inside their own code. Touying knows their environments and replays what they change, so a warning for one of those is a gap in touying and not in your slide. Please report it. The known gaps are:

- environments of ctheorems 2.x with `defer: true` or a `number:` of their own,
- Theorion environments inside the `context` of another function.

## What touying does not see

Touying finds changes in the content of a slide and in the document. It does not see these, and the warning does not always catch them:

- a counter that a show rule steps, like `show emph: it => { counter("x").step(); it }`,
- a change inside a `context` of your own that is announced inside that same `context`.

One more case is a `context` that changes the same counter as an element does, with a reset or an `n => n * 2` that you announced. It is not in the content of the slide, so touying does not know where it stands among the elements. The steps of that counter then come after the changes that touying sees, and a reset or a set to a number in the same slide can give the wrong number.

The footnotes that note-style citations make, like the style `"chicago-notes"`, only exist once the bibliography is laid out, two layout passes later than other footnotes. Touying rewinds the footnote counter on later subslides by taking back the footnotes that the subslide before made, so they number as expected. If a slide changes `counter(footnote)` itself, with a set or an `n => n * 2`, and comes after a slide with such a citation, the numbers can need more layout passes than Typst makes. Typst then warns that the document did not converge.

## When the document does not settle

Typst lays the document out again until nothing changes, but at most five times. A deck with a `#pause` uses four of them, and a few combinations, like numbered headings in the body of a slide or footnotes from citations, use all five. A closure that reads from the document can need more, and then Typst warns that the document did not converge within five attempts, and the numbers on some subslides are wrong. Read less in the closure, use a query with `touying-here()`, or write the change outside of the `context`.
