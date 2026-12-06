// What changed in Touying 0.8.1: every change of behaviour and every new feature,
// one slide or more for each. Fixes are not shown, see the changelog.
//
// Every slide says what it shows in 0.8.1 and what it showed in 0.8.0. To see the
// difference, compile this document twice and flip through both:
//
//   typst compile examples/changes/0-8-1.typ                     (0.8.1)
//
// and again with the import below changed to "@preview/touying:0.8.0" and
//
//   typst compile --input old=true examples/changes/0-8-1.typ    (0.8.0)
//
// `old=true` leaves out what 0.8.0 cannot compile at all. Two more switches show
// what only exists in a handout and on a second screen:
//
//   --input handout=true      the same document as a handout
//   --input notes=true        with the speaker notes on a second screen
#import "/lib.typ": *
#import themes.simple: *

#let old = sys.inputs.at("old", default: "false") == "true"
#let handout = sys.inputs.at("handout", default: "false") == "true"
#let notes = sys.inputs.at("notes", default: "false") == "true"

// A box that says what to look at, and what 0.8.0 did instead.
#let compare(new, was) = block(
  width: 100%,
  inset: 8pt,
  fill: luma(245),
  stroke: (left: 2pt + rgb("#2a7ae2")),
)[
  *0.8.1:* #new \
  *0.8.0:* #was
]

// The numbers of the figures and equations start at 1 where a group of slides
// starts, so the slides can say which numbers they show.
#let restart-numbers() = {
  counter(figure.where(kind: image)).update(0)
  counter(math.equation).update(0)
}

#let sample-figure(caption) = figure(
  rect(width: 2cm, height: 6mm),
  caption: caption,
)

#let counted = counter("counted")
#let doubled = counter("doubled")
#let footer-figures = counter(figure.where(kind: "footer"))

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    // The setup show rule is the only place for the fields that decide what the
    // whole document is.
    handout: handout,
    handout-subslides: if handout { (1, -1) } else { auto },
    show-notes-on-second-screen: if notes { right } else { none },
    // Frozen counters are exact for any change, not only for steps of one size.
    frozen-counters: (
      counted,
      doubled,
      footer-figures,
      counter(figure.where(kind: "demo")),
    ),
    // Runs again in 0.8.1. 0.8.0 dropped it silently.
    slide-preamble: text(
      size: 10pt,
      fill: gray,
    )[Slide preamble: this line is made by `slide-preamble`.],
    // The new-section slides would hide the slides that are compared.
    new-section-slide-fn: none,
  ),
  // Used by the slide about headers and footers.
  footer: figure(
    rect(width: 3mm, height: 1mm),
    kind: "footer",
    supplement: [Footer],
    caption: [in the footer],
  ),
)

#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)")
#set text(size: 18pt)

= Touying 0.8.1

== What this document shows

Every slide of this document shows one change of behaviour or one new feature of
Touying 0.8.1, and says what 0.8.0 did instead. The changes come in the order of
the changelog.

#compare(
  [the slides are as they say.],
  [flip through a compile with 0.8.0 to see where they are wrong.],
)

= Behaviour changes

== An em dash between words stays in the sentence

This is one sentence --- with a dash in the middle of it, and it is one slide.

#compare(
  [the dash stays in the sentence, as everything on this slide.],
  [a `---` between inline content started a new slide and dropped the dash.],
)

// The deferred config is for the next slide only.
#show: touying-set-config.with(defer: true, config-common(
  handout-subslides: <second-stage>,
))

== A bare waypoint label keeps its last subslide in a handout

#waypoint(<first-stage>, advance: false)
Stage one.
#waypoint(<second-stage>)
Stage two.
#pause
Stage three, still in the second waypoint.

The handout of this slide is selected with the label `<second-stage>`.
Compile with `--input handout=true`.

#compare(
  [the handout shows the last subslide of the waypoint, with all three stages.],
  [it showed every subslide of the waypoint, two pages.],
)

#show: touying-set-config.with(defer: true, config-common(
  handout-subslides: if handout { (1, -1) } else { auto },
))

== Footnotes are numbered per slide, not per page

#set text(size: 21pt)

#lorem(40)#footnote[One.] #lorem(25)#footnote[Two.]

#lorem(45)#footnote[Three.]

#pause

A late footnote#footnote[Four.] on the second subslide.

#compare(
  [the footnotes are 1, 2, 3 on both subslides, 3 stays on the page the slide overflows onto, and 4 follows.],
  [the counter was reset on every page, so the overflow page started again at 1.],
)

== Frozen counters take any change

#counted.update(0)
#doubled.update(0)
The counters start at zero on this slide. One is set to a number and then
stepped, the other is set and then doubled. The next slide shows where they end.

#counted.update(5)
#doubled.update(3)

#pause

#counted.update(n => n + 2)
#doubled.update(n => n * 2)

== Where the counters end up

The counters are #context counted.get().first() and #context doubled.get().first().

#compare(
  [7 and 6: a set, a step and a doubling are replayed as written.],
  [only changes that add the same amount on every subslide came out right, so a doubling or a set drifted.],
)

== A figure and an equation count once

#restart-numbers()

#sample-figure([First figure])

$ a = b $

#pause

#sample-figure([Second figure])

$ c = d $

== The next slide continues the count

#sample-figure([Third figure])

$ e = f $

#compare(
  [this figure is 3 and this equation (3), on every subslide.],
  [the numbers of the slide before counted the subslides again.],
)

== Handouts freeze counters as well

#restart-numbers()

Compile with `--input handout=true` and compare with the presentation.

#sample-figure([A figure])
#pause
#sample-figure([Another figure])

#compare(
  [a page of the handout shows the numbers of the same page of the presentation: the last page has Figure 2.],
  [a handout counted every page it shows by itself, and a slide behind a hidden subslide started from a drifted number.],
)

== Headers and footers are frozen too

The footer of every page has a figure of its own kind. Its number is the same
on every subslide of a slide, and the next slide counts on from it.

#pause

Look at the number of the figure in the footer on both subslides.

#compare(
  [the footer shows the same number on both subslides.],
  [the footer figure counted once for every subslide.],
)

== Speaker notes do not number the slides

#restart-numbers()

#speaker-note[
  The note has an equation $ n = m $ and a figure #sample-figure([In the note]).
]

This slide has the equation $ k = l $ and its note has an equation and a figure.
Compile with `--input notes=true` to see the notes on a second screen.

#pause

Second subslide.

== The slide after the note

$ o = p $

#compare(
  [the equation of the slide before is (1) and this one is (2), as if the note was not there.],
  [the equation and the figure of a note counted once for every subslide that shows the note, and moved the numbers of the slides.],
)

== The slide preamble runs again

The line at the top of every slide in this document, in gray, is the
`slide-preamble` of the config.

#compare(
  [the gray line is on every slide.],
  [`slide-preamble` was dropped silently, so the line is missing.],
)

== An outline lists the elements of an animated slide once

#figure(
  rect(width: 2cm, height: 6mm),
  kind: "demo",
  supplement: [Demo],
  caption: [First demo],
)

#pause

#figure(
  rect(width: 2cm, height: 6mm),
  kind: "demo",
  supplement: [Demo],
  caption: [Second demo],
)

#pause

#outline(title: none, target: figure.where(kind: "demo"))

#compare(
  [the two figures are listed once each.],
  [they were listed once for every subslide.],
)

== A recalled slide goes back in time <recalled>

#restart-numbers()

$ p = q $

#pause

$ r = s $

== The slide after the recalled slide

$ t = u $

#compare(
  [this equation is (3), and the recalled slide behind it does not change the numbers after it.],
  [the recalled slide counted on, and the slides behind it came out higher.],
)

#touying-recall(<recalled>)

== Behind the recall

$ v = w $

The recalled slide before this one shows its equations as they were the first
time, (1) and (2). Its header shows the heading of the slide it copies, and the
slide number in the footer is the one of the original slide.

#compare(
  [this equation is (4), the slide number counts on without the recalled pages.],
  [the recalled equations counted on, and the following slides were numbered one higher for every recalled page.],
)

== Animated content can be recalled per subslide

#figure(
  [A figure that is animated #pause inside],
  caption: [Animated figure],
) <animated>

== Recalled at its first subslide

#if old [
  0.8.0 cannot recall a subslide of animated labelled content, it fails with a
  message that the content has no subslide dimension. Compile without `old`.
] else [
  #touying-recall(<animated>, subslides: 1)

  #compare(
    [the figure as it was on the first subslide, with the number it had there.],
    [an error that the content has no subslide dimension.],
  )
]

= New features

== A speaker note keeps its content in the pdfpc metadata

#speaker-note[A note with *emphasis* and an equation $ a^2 + b^2 = c^2 $.]

#context {
  let found = query(<pdfpc>).filter(it => (
    it.value.at("t", default: none) == "Note"
  ))
  let body = if found.len() > 0 {
    found
      .last()
      .value
      .at("body", default: [(there is no `body` in the metadata)])
  }
  [The note, typeset from its metadata: #body]
}

#compare(
  [the content of the note is in the metadata as `body`, next to the text in `v`.],
  [only the text `v` was there, so there is nothing to typeset.],
)

== `touying-reduce` takes a function

#if old [
  0.8.0 cannot wrap a function with `touying-reduce`, it fails with a message
  that it needs a module. Compile without `old`.
] else [
  #let box-with-pause = touying-reduce.with(block.with(stroke: 1pt, inset: 8pt))

  #box-with-pause[
    The body of a function that is wrapped once. #pause
    The body is animated like any slide content.
  ]

  #compare(
    [`#pause` works inside the body of the wrapped function.],
    [only packages could be wrapped, and a `#pause` inside a function failed with `Unsupported mark`.],
  )
]

== A label after a wrapper call goes on what it returns

#if old [
  In 0.8.0 a label after a `touying-fn-wrapper-raw` call was dropped by Typst
  with a warning. Compile without `old`.
] else [
  #alert[This text is marked.] <marked>

  #context [The label is found by a query: #query(<marked>).len() element.]

  #compare(
    [the label is found by a query.],
    [Typst dropped the label with a warning.],
  )
]
