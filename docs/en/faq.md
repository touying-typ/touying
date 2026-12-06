---
sidebar_position: 4
---

# Frequently Asked Questions

## Themes and Configuration

### How do I choose or switch themes?

Import a theme and apply it with `#show`:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme
= Section

== Slide

This uses the simple theme.
```

Available themes: `simple`, `default`, `metropolis`, `aqua`, `dewdrop`, `stargazer`, `university`.

### How do I customize theme colors?

Pass a `config-colors(...)` argument to your theme:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-colors(primary: rgb("#d94f00")),
  config-info(title: [Custom Color], author: [Author]),
)

= Section

== Slide

The header now uses the custom primary color.
```


### How do I access the current theme colors in slide content?

Theme colors live on `self.colors`. In ordinary slide content, wrap a function with `touying-fn-wrapper-raw` so Touying can pass the current slide context as `self`:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *

#show: simple-theme.with(aspect-ratio: "16-9")

= Section

== Slide

#touying-fn-wrapper-raw((self: none) => text(fill: self.colors.primary)[
  This text uses the current theme's primary color.
])

#touying-fn-wrapper-raw((self: none) => rect(
  fill: self.colors.secondary,
  width: 4em,
  height: 1em,
))
```

If you are writing a theme method or callback that already receives `self`, access colors directly as `self.colors.primary`, `self.colors.neutral-lightest`, and so on.

:::note
You may still use `touying-fn-wrapper`, but the `raw` variant does not escape the pause flow and can be nested in all animation methods and itself, see [here](https://github.com/touying-typ/touying/blob/main/tests/features/alert/test.typ). 
:::

---

## Layout and Columns

### How do I create a two-column layout?

Use `slide` with a `composer` argument to split content into columns:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme
#slide(composer: (1fr, 1fr))[
  == Left Column

  Some text on the left side.
][
  == Right Column

  Some text on the right side.
]
```

For equal widths you may also omit the `composer` argument.
For unequal widths, adjust the fractions, e.g. `(2fr, 1fr)`.

### How do I place content at an absolute position?

Use Typst's `place` function for absolute positioning:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme
#slide[
  Main slide content here.

  #place(bottom + right, dx: -1em, dy: -1em)[
    #rect(fill: blue.lighten(80%), inset: 0.5em)[Note]
  ]
]
```

### How do I fit content to fill the remaining slide height or width?

Use `utils.fit-to-height` or `utils.fit-to-width`:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme
#slide[
  #utils.fit-to-width(1fr)[
    == This heading fills the slide width
  ]

  Some content below.
]
```

---

## Table of Contents

### How do I display a table of contents?

Use `components.adaptive-columns` wrapping Typst's built-in `outline`:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *

#show: simple-theme.with(aspect-ratio: "16-9")

== Outline <touying:hidden>

#components.adaptive-columns(outline(title: none, indent: 1em))

= First Section

== Introduction

Hello, Touying!

= Second Section

== Details

More content here.
```

The `<touying:hidden>` label hides the outline slide from the outline itself.


### How do I keep only the main outline and disable automatic section slides?

Some themes generate an automatic section slide (often an outline or section overview) when they see a new top-level section (`=`). Disable those generated section slides with `config-common(new-section-slide-fn: none)`, then keep only the main outline slide you write yourself:

```example
#import "@preview/touying:0.8.0": *
#import themes.metropolis: *

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-common(new-section-slide-fn: none),
)

== Outline <touying:hidden>

#components.adaptive-columns(outline(title: none, indent: 1em))

= First Section

== First Slide

= Second Section

== Second Slide
```

### How do I add numbering to sections in the outline?

Use the `numbly` package together with `#set heading(numbering: ...)`:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#import "@preview/numbly:0.1.0": numbly

#set heading(numbering: numbly("{1}.", default: "1.1"))

#show: simple-theme.with(aspect-ratio: "16-9")

== Outline <touying:hidden>

#components.adaptive-columns(outline(title: none, indent: 1em))

= First Section

== First Slide

= Second Section

== Second Slide
```

### How do I show a progressive/highlighted outline?

Use `components.progressive-outline` to highlight the current section:

```example
#import "@preview/touying:0.8.0": *
#import themes.dewdrop: *

#show: dewdrop-theme.with(aspect-ratio: "16-9")

= First Section

== Outline

#components.progressive-outline()

= Second Section

== Slide
```

---

## Bibliography and Citations

### How do I show citations as footnotes?

Set `config-common(show-bibliography-as-footnote: true)` and call the bibliography at the end of your slideshow. If the style of your bibliography does this automatically, like `"chicago-notes"` don't set this to `true`.

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *

#let bib = bytes(
  "@book{knuth,
    title={The Art of Computer Programming},
    author={Donald E. Knuth},
    year={1968},
    publisher={Addison-Wesley},
  }",
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(show-bibliography-as-footnote: true),
)

= Citations

== Footnote Example

This is a famous book. @knuth

== Bibliography
#bibliography(bib)
```

The bibliography has to be part of the document for the footnote citations to resolve. If you don't want to show the list of references at all, call it as `hide(bibliography(bib))` instead.

If you wish to invoke it on a slide with other content you must be careful not to invoke it multiple times.
This may happen automatically if the slide you place the bibliography on has more than one subslide. In that case wrap it with `only("h", bibliography(bib))`, which only emits it once at the time of invocation. 

---

## Speaker Notes

### How do I add speaker notes to a slide?

Use the `#speaker-note[...]` function anywhere in a slide:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme
#slide[
  == My Slide

  Visible content here.

  #speaker-note[
    - Remind the audience of the previous topic.
    - Emphasize the key takeaway.
    - Time check: should be at 10 min mark.
  ]
]
```

Speaker notes do not appear in the slide output by default.

### How do I show speaker notes on a second screen?

Use `config-common(show-notes-on-second-screen: right)` to show notes beside the slides:

```typst
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(show-notes-on-second-screen: right),
)
```

We support the alignments `top`, `bottom`, `left` and `right`. The page is doubled along
the corresponding axis and the extra half is pushed into the margin, so the
slide keeps its own dimensions.

This is compatible with presenter tools like [pdfpc](https://pdfpc.github.io/) and [pympress](https://github.com/Cimbali/pympress).

---

## Slide Numbering and Appendix

### How do I display slide numbers in the footer?

Most themes already show the slide number. To change what is shown, pass the theme's own footer option (`footer-right` for the simple theme, see the page of your theme). Use `utils.slide-counter.display()` for the current slide number and `utils.last-slide-number` for the total:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  footer-right: context [
    Slide #utils.slide-counter.display() of #utils.last-slide-number
  ],
)

= Section

== First Slide

The footer shows the slide number.

== Second Slide

Still counting.
```

### How do I remove the number from a heading?

The label `<touying:unnumbered>` sets `numbering: none` on that heading, so it has no number on its slide or in the outline, and the headings after it carry on without a gap.

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #set heading(numbering: "1.1")
>>> #show: simple-theme
= Section

== Numbered

This heading has a number.

== Unnumbered <touying:unnumbered>

This heading has no number.
```

### How do I use an appendix so it doesn't affect the slide count?

Apply `#show: appendix` after your main content. Slides after this point do not increment the slide counter:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>>
>>> #show: simple-theme.with(aspect-ratio: "16-9")

= Main Content

== Introduction

This is slide 1.

== Results

This is slide 2.

#show: appendix

= Appendix

== Extra Material

This slide is in the appendix and does not increment the main counter.
```

---

## Animations and Dynamic Content

### How do I use `#pause` to reveal content step by step?

Place `#pause` between content blocks within a `#slide`:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme
#slide[
  First point.

  #pause

  Second point revealed on click.

  #pause

  Third point revealed on second click.
]
```

### How do I show content only on specific subslides?

Use `#only("...")` to show content on particular subslides, or `#uncover("...")` to show it while reserving its space:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme
#slide[
  #only("1")[Shown on subslide 1 only.]
  #only("2-")[Shown from subslide 2 onward.]
  #uncover("3-")[Revealed on subslide 3, space reserved before.]
]
```

You may also use `"h"` to specify the current subslide from the flow that the pauses create, or combine all strings with `"!"` which inverts the selection.
For more details see the [*dynamics* section](./tutorials/dynamic/simple.md).

### Why doesn't `#pause` work inside other animation commands or in `context` expressions?

`#pause` uses metadata injection that does not work inside `context { ... }` blocks. Use the callback-style `slide` instead to access `self.subslide`. But you must specify the `repeat` count yourself.

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme
#slide(repeat: 3, self => {
  let (uncover, only) = utils.methods(self)
  [First content.]
  linebreak()
  uncover("2-")[Revealed on subslide 2.]
  linebreak()
  only("3")[Only on subslide 3.]
})
```

All auto-counting animation functions are based on `touying-fn-wrapper` which cannot be nested in itself and `context`. You may however nest `touying-fn-wrapper-raw` inside itself, `touying-fn-wrapper` and thus all animation functions. But not inside `context`!

### How do I use `#pause` inside a CeTZ drawing?

Use `touying-reduce` or the alias `touying-diagram` to wrap CeTZ canvas so Touying can animate it: Note the array syntax `(•,)` around animation commands.

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme
#import "@preview/cetz:0.5.3"

#let cetz-canvas = touying-reduce.with(cetz)

#slide[
  #cetz-canvas({
    import cetz.draw: *
    rect((0, 0), (4, 3))
    (pause,)
    circle((2, 1.5), radius: 1)
  })
]
```

### How do I use `#pause` inside a Fletcher diagram?

Use `touying-reduce` to wrap Fletcher diagrams so Touying can automatically find the Fletcher reducer bindings:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme
#import "@preview/fletcher:0.6.0" as fletcher: diagram, node, edge

#let fletcher-diagram = touying-reduce.with(fletcher)

#slide[
  #fletcher-diagram(
    node((0, 0), [A]),
    edge("->"),
    pause,
    node((1, 0), [B]),
  )
]
```
Note that fletcher does not need the array syntax, writing it is also okay however.

### How do I show alternative content across subslides?

Use `#alternatives` to swap between different content versions:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme
#slide[
  The answer is: #alternatives[42][*forty-two*][_the ultimate answer_].
]
```

### How do I enable handout mode (no animations)?

Set `config-common(handout: true)` in your theme setup:

```typst
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(handout: true),
)
```

In handout mode, only the final subslide of each slide is output.

---

## Fonts and Text

### How do I change the font for my presentation?

Use a `#set text(...)` rule before or after your theme setup:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.metropolis: *
>>>
>>> #show: metropolis-theme.with(
>>>  aspect-ratio: "16-9",
>>>  config-info(title: [Custom Font]),
>>> )

#set text(font: "New Computer Modern", size: 22pt)

= Section

== Slide

Text now uses the custom font.
```

For math, also set the math font:

```typst
#show math.equation: set text(font: "New Computer Modern Math")
```

### How do I justify paragraph text?

Use `#set par(justify: true)`:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme

#set par(justify: true)

== Justified Text

#lorem(40)

```

---

## Headings and Sections

### How do I disable automatic section slides?

Set `config-common(new-section-slide-fn: none)`:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.metropolis: *
>>>
#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-common(new-section-slide-fn: none),
  config-info(title: [No Auto Sections]),
)

= Section

== Slide

No automatic section slide was created for the `= Section` heading.
```

### How do I write content on section slides?

By default touying has `config-common(receive-body-for-new-section-slide-fn: false)`, also for all deeper subsections. Which means the content you write for a slide that has a section slide goes onto another slide. If you wish to add content to the section slide you can set the above field to `true`.


```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.metropolis: *
>>>
#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-info(title: [content slides next to section slides]),
  config-common(receive-body-for-new-section-slide-fn: true)
)

= Section
This goes on the section slide itself.
---
Here is my content for this section.

== Slide
And this works normally.
```
You can only add speaker notes to the section slide if `receive-body-...` is true.

### How do I hide section slides, or keep headings out of outlines/bookmarks?

`<touying:hidden>` does not remove the ordinary slide content under that heading from the PDF output. It makes the generated invisible heading unnumbered, unoutlined, and unbookmarked, and it skips the automatic section/subsection slide that the heading would otherwise trigger.

This makes it suitable for slides such as an outline slide that should remain in the PDF, but should not appear in outlines/bookmarks or create an extra section slide:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme
== Outline <touying:hidden>

#components.adaptive-columns(outline(title: none, indent: 1em))

= First Section

== First Slide

Hello, Touying!
```

If you need to temporarily remove a slide, delete or comment out the corresponding content.

### How do I exclude a slide from the outline but still show it?

Use the `<touying:unoutlined>` label:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme
== Outline <touying:hidden>

#components.adaptive-columns(outline(title: none, indent: 1em))

= Section

== Normal Slide

Appears in the outline.

== Interstitial Slide <touying:unoutlined>

This slide shows but is not listed in the outline.

== Another Normal Slide

Also appears in the outline.
```

### How do I control which heading level creates a new slide?

Use `config-common(slide-level: ...)`. The default varies by theme:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(slide-level: 2),
)

= Section

This text is part of the section slide.

== Subsection Slide

Each `==` heading creates a new slide.

=== Sub-subheading

Sub-subheadings do not create new slides.
```

### How do I add a custom header or footer?

Use `config-page(header: ..., footer: ...)`:

```example
#import "@preview/touying:0.8.0": *
#import themes.default: *

#show: default-theme.with(
  aspect-ratio: "16-9",
  config-page(
    header: text(gray)[My Custom Header],
    footer: context align(right, text(gray)[
      Slide #utils.slide-counter.display()
    ]),
  ),
)

= Section

== Slide

Slide with a custom header and footer.
```

---

## config-common Reference

### How do I prevent slide content from overflowing to the next page?

Use `config-common(breakable: false)` to prevent slide content from automatically overflowing to the next page. By default (`breakable: true`), content that exceeds the slide height creates new pages. When set to `false`, content is constrained to a single page using a non-breakable block, which is useful for ensuring a strict one-to-one mapping between source slides and output pages — especially in agentic workflows where an agent needs to reason about slide boundaries.

Related parameters:

- **`clip`** (default `false`): When `true`, content that exceeds the slide height is visually truncated.
- **`detect-overflow`** (default `auto`: on when `breakable` is `false`): When on, a layout measurement is performed and a warning is emitted if the content height exceeds the available slide height, making it easy to catch overflow early. Compilation continues. Set to `false` to avoid the extra layout overhead.

```typst
// Prevent overflow, warn on overflow (default behavior when breakable: false)
#show: simple-theme.with(
  config-common(breakable: false),
)

// Prevent overflow and visually clip overflowing content
#show: simple-theme.with(
  config-common(breakable: false, clip: true),
)

// Prevent overflow, disable overflow detection (performance-first)
#show: simple-theme.with(
  config-common(breakable: false, detect-overflow: false),
)
```

You can also switch these settings mid-presentation using `touying-set-config`:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
>>> #show: simple-theme.with(config-common(breakable: false))
== This slide's overflow will be clipped

// Enable clipping for a specific slide
#show: touying-set-config.with(config-common(clip: true))

#lorem(500)
```

### How do I use a semi-transparent cover instead of fully hiding content?

Use `config-methods(cover: utils.alpha-changing-cover)`:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-methods(cover: utils.alpha-changing-cover),
)

= Section

== Slide

#pause
This content is shown with a low alpha cover.
```

You may also use `utils.color-changing-cover` wich should be faster to compile.
The default is `utils.hiding-cover`.

### How do I change how footnote markers look?

Use `config-common(footnote-style: ..)`, i.e. the function you would otherwise pass to `show footnote: ..`:

```typst
#show: simple-theme.with(
  config-common(footnote-style: it => super(emph(it))),
)
```

A `show footnote: it => ..` rule of your own only reaches real, revealed footnotes. A footnote still covered by `#pause` is not a real footnote yet -- touying draws a width-reserving placeholder in its place -- so your rule would not reach it and the two would look different. `footnote-style` is used for both.

See [Writing Your Own Cover Function](./tutorials/dynamic/cover.md#writing-your-own-cover-function) for why a covered footnote is drawn that way, and what a custom `cover` method has to declare.

### How do I use preamble to insert content before the slides?

`config-common(preamble: ...)` runs once, before the first slide of the presentation. The theme decides what comes before each subslide: `simple`, for example, shows the slide's heading there and takes its own `subslide-preamble` argument:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(preamble: text(gray)[This appears once, before the first slide's content]),
  subslide-preamble: [Special prelude for each subslide],
)

= Section

== Slide

Content here.

#pause

More content.
```

There is the `preamble`, `slide-preamble`, `subslide-preamble` and `page-preamble`, named based on when they run. Only the page-preamble runs before the header of the slide, the others after the first page header of their respective content.

### How do I use `---` to separate slides?

Set `horizontal-line-to-pagebreak: true` (default) and use `---` to create page breaks:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(horizontal-line-to-pagebreak: true),
)

= First Section

== Slide One

Content here.

---

== Slide Two

Separated by horizontal rule.
```

---

## Testing and Development

### How do I run Touying's test suite?

Touying uses the [tytanic](https://github.com/Myriad-Dreamin/tytanic) test framework. Install it with:

```bash
cargo binstall tytanic
```

Run tests with:

```bash
tt run
```

Tests are organized in the `tests/` directory:

- `features/` — Feature tests for core functionality
- `themes/` — Theme-specific tests
- `integration/` — Third-party package integration tests (cetz, fletcher, pinit, theorion, codly, mitex)
- `issues/` — Regression tests for reported issues
- `examples/` — Example tests from the documentation

### How do I contribute to Touying?

To contribute to Touying:

1. Fork the repository on GitHub
2. Create a new branch for your changes
3. Make your changes following the existing code style
4. Format your code with [typstyle](https://github.com/Myriad-Dreamin/typstyle)
5. Run `tt run` to ensure all tests pass
6. Submit a pull request with a clear description of your changes

---

## Miscellaneous

### How do I set the presentation title, author, date, etc.?

Use `config-info(...)`:

```example
#import "@preview/touying:0.8.0": *
#import themes.metropolis: *

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-info(
    title: [My Presentation],
    subtitle: [A Subtitle],
    author: [Jane Doe],
    date: datetime.today(),
    institution: [My University],
    contact: [contact\@mail.com],
  ),
)

#title-slide()

= Introduction

== First Slide

Content here.
```

### How do I override the config for a single slide?

Use `touying-set-config` around the content you want to change:

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme
#slide[
  Normal slide.
]

#touying-set-config(config-page(fill: rgb("#fff3cd")))[
  #slide[
    This slide has a yellow background.
  ]
]

#slide[
  Back to normal.
]
```


### How do I access global or slide config information?

Use `touying-get-config` at the position you want to know the config. The config is only accessible during `context` time, thus computing with this may lead to problems.
> If you write this inside a slide that has local config, the local config will be returned instead of the global config.

```example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#show: simple-theme.with(
  config-info(author: "Beautiful Name")
)
#slide(config:config-colors(primary: rgb("ABCDEF")))[
  #touying-get-config().info.author
  
  #touying-get-config().colors.primary
]
```

### How do I compile my Touying presentation?

Touying is a pure Typst package — there is no separate build step:

```bash
typst compile slides.typ
```

For live preview during editing:

```bash
typst watch slides.typ
```

Or use the [Tinymist](https://marketplace.visualstudio.com/items?itemName=myriad-dreamin.tinymist) VS Code extension for instant in-editor preview.

### How do I create a multi-file presentation?

Import `lib.typ` from the main entry file and use `include` for sections:

```typst
// main.typ
#import "@preview/touying:0.8.0": *
#import themes.simple: *

#show: simple-theme.with(aspect-ratio: "16-9")

#include "intro.typ"
#include "methods.typ"
#include "results.typ"
```

Each included file uses headings normally — no extra imports needed in each file.

### How do I display the current section name in the header or footer?

Use `utils.display-current-heading(...)` or `utils.display-current-short-heading(...)`:

```example
#import "@preview/touying:0.8.0": *
#import themes.default: *

#show: default-theme.with(
  aspect-ratio: "16-9",
  config-page(
    header: context text(gray)[
      #utils.display-current-heading(level: 1)
    ],
  ),
)

= My Section

== Slide

The header shows the current section name.
```

### How do I use Touying with the `pinit` package for pin annotations?

Import both packages and use `#pin`/`#pinit-highlight` inside slides as normal:

```example
#import "@preview/touying:0.8.0": *
#import "@preview/pinit:0.2.2": *
#import themes.simple: *

#show: simple-theme.with(aspect-ratio: "16-9")

#slide[
  A #pin(1)key term#pin(2) to highlight.

  #pinit-highlight(1, 2)
]
```

For animated pin reveals, use the callback-style slide so `#pause` interacts correctly with pinit.

### How do I freeze counters (figures, equations) across subslides?

Touying freezes common counters between subslides by default. To freeze additional counters, pass a counter array to `frozen-counters`:

```typst
#show: simple-theme.with(
  config-common(frozen-counters: (counter("my-custom-counter"),)),
)
```

### How do I disable/enable warnings?

Touying uses `uniwarn` for its warnings with the namespace `touying`.
We bind the functions into touying so you can directly do

```typst
#import "@preview/touying:0.8.0": *

//to disable the warnings emitted by touying
#touying-disable-warnings()
//to reenable the warnings emitted by touying
#touying-enable-warnings()
```

But you can also do

```typst
#import "@preview/uniwarn:0.1.1"
#uniwarn.disable-warnings("touying")
#uniwarn.enable-warnings("touying")
```