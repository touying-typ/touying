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
// `old=true` leaves out what 0.8.0 cannot compile at all. The slides that are
// about handouts are best seen as one, with
//
//   typst compile --input export-mode=handout examples/changes/0-8-1.typ
#import "/lib.typ": *
#import themes.simple: *

#let old = sys.inputs.at("old", default: "false") == "true"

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

// 0.8.0 converts a label by default and does not take `auto` for it.
#let label-conversion(value) = if old {
  config-common()
} else {
  config-methods(convert-label-to-short-heading: value)
}

#let counted = counter("counted")
#let doubled = counter("doubled")
#let announced = counter("announced")
#let footer-figures = counter(figure.where(kind: "footer"))

// The footer of every page, as code that the slide about headers and footers
// shows and the setup show rule runs.
#let footer-code = ```typ
figure(rect(width: 3mm, height: 1mm), kind: "footer", supplement: [Footer], caption: [in the footer])
```

// The code of a slide as a box in the pdf. `show-code` only shows it. `demo`
// shows it on the left and runs the very same source for the right, so the box
// cannot differ from what the slide does. `old-code` is what runs instead in a
// compile with 0.8.0, for code that 0.8.0 cannot run. `before` goes above the
// code, `intro` and `after` below the two columns.
#let show-code(code) = block(
  width: 100%,
  breakable: false,
  inset: 6pt,
  fill: white,
  stroke: 0.5pt + gray,
  radius: 3pt,
  text(size: 18pt, code),
)

#let demo-scope = (
  pause: pause,
  speaker-note: speaker-note,
  touying-recall: touying-recall,
  counted: counted,
  doubled: doubled,
  announced: announced,
) + if old {
  (:)
} else {
  (
    touying-notify-contextual-update: touying-notify-contextual-update,
    touying-select-real: touying-select-real,
  )
}

#let demo(code, old-code: none, before: none, intro: none, after: none) = {
  let source = if old and old-code != none { old-code } else { code }
  grid(
    columns: (3fr, 2fr),
    column-gutter: 12pt,
    [#before #show-code(code)],
    eval(source.text, mode: "markup", scope: demo-scope),
  )
  v(0.4em)
  intro
  after
}

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    // A handout shows the first and the last subslide of every slide.
    handout-subslides: (1, -1),
    // The counters that the slides change. They are frozen, so they stay the
    // same on every subslide of a slide.
    frozen-counters: (
      counted,
      doubled,
      announced,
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
  footer: eval(footer-code.text, mode: "code"),
)

#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)")
#set text(size: 24pt)

= Behaviour changes

== A dash inside a sentence no longer starts a new slide

This is one sentence --- with a dash in the middle of it, and it is one slide.

#compare(
  [a `---` between inline content is part of the sentence. Blank lines around it still make it a slide break.],
  [every `---` was read as a horizontal line: it started a new slide and the dash was dropped.],
)

// The deferred config is for the next slide only.
#show: touying-set-config.with(defer: true, config-common(
  handout-subslides: if old { (1, -1) } else { <second-stage> },
))

== A waypoint label in a handout selects the last subslide of the waypoint

#waypoint(<first-stage>, advance: false)
Stage one.
#waypoint(<second-stage>)
Stage two.
#pause
Stage two, continued.

This slide has `handout-subslides: <second-stage>`.
Compile with `--input export-mode=handout` to see the handout.

#compare(
  [the handout has one page, the last subslide of `<second-stage>`, where all three stages are visible.],
  [`handout-subslides` accepted no waypoint labels. A handout with one failed to compile.],
)

#show: touying-set-config.with(defer: true, config-common(
  handout-subslides: if old { (1, -1) } else { "waypoints" },
))

== A handout can keep one page per waypoint

#waypoint(<phase-a>, advance: false)
Phase A.
#waypoint(<phase-b>)
Phase B.
#pause
Phase B, second half.
#waypoint(<phase-c>)
Phase C.

This slide has `handout-subslides: "waypoints"`.
Compile with `--input export-mode=handout` to see the handout.

#compare(
  [three pages, one per waypoint, each showing the last subslide of its waypoint.],
  [`"waypoints"` was not a valid value for `handout-subslides`.],
)

#show: touying-set-config.with(defer: true, config-common(
  handout-subslides: if old { (1, -1) } else { not-wp(not-wp(<range-b>)) },
))

== A range marker in a handout keeps every subslide it spans

#waypoint(<range-a>, advance: false)
Range A.
#waypoint(<range-b>)
Range B.
#pause
Range B, second half.
#waypoint(<range-c>)
Range C.

This slide has `handout-subslides: not-wp(not-wp(<range-b>))`.
Compile with `--input export-mode=handout` to see the handout.

#compare(
  [two pages, both subslides of `<range-b>` and no others. Unlike a bare label, a range marker keeps every subslide it covers.],
  [`handout-subslides` accepted no waypoint markers. A handout with one failed to compile.],
)

#show: touying-set-config.with(defer: true, config-common(
  handout-subslides: (1, -1),
))

== `measure` returns the tallest subslide of a waypoint

#let measured = [
  #waypoint(<wp-one>, advance: false)
  A line.
  #waypoint(<wp-two>)
  #only(2)[\ A second line.]
  #only(3)[\ Three \ more \ lines.]
]

#context {
  let one = measure(measured, subslide: <wp-one>).height
  let two = measure(measured, subslide: <wp-two>).height
  [`<wp-one>` shows one line and measures #calc.round(one / 1pt) pt. `<wp-two>`
    spans two subslides, with two and with four lines, and measures
    #calc.round(two / 1pt) pt.]
}

#compare(
  [a waypoint label gives the largest size over all subslides of the waypoint, here the four lines.],
  [only the first subslide of the waypoint was measured.],
)

== Footnote numbers restart per slide, not per page

#set text(size: 21pt)

#demo(```typ
#lorem(17)#footnote[One.] #lorem(12)#footnote[Two.]
#lorem(15)#footnote[Three.]
#pause
Late#footnote[Four.]
```,
  after: compare(
    [the numbers are 1, 2, 3 on both subslides, also on the page the slide overflows onto. The late footnote is 4.],
    [the counter was reset on every page, so the overflow page started at 1 again.],
  ),
)
    
#par(hanging-indent: 1.25em, highlight[This is still a bit unstable])

#show: touying-set-config.with(defer: true, config-common(
  reset-footnote-number-per-slide: false,
))

== Footnote numbers can continue over several slides

#demo(```typ
A first footnote#footnote[Alpha.]
#pause
A second one#footnote[Beta.]
```,
  before: show-code(```typ
  config-common(reset-footnote-number-per-slide: false)
  ```),
)

== The next slide continues the footnote numbers

#demo(```typ
Numbering continues#footnote[Gamma.]
#pause
Same number#footnote[Delta.]
```,
  after: compare(
    [with `reset-footnote-number-per-slide: false` the numbering continues from the slide before, and both subslides of a slide show the same numbers.],
    [the numbers of a slide ran ahead from one subslide to the next.],
  ),
)

#show: touying-set-config.with(defer: true, config-common(
  reset-footnote-number-per-slide: true,
))

== Frozen counters replay any kind of update

#demo(```typ
#let disp-cnt()=[counted=#counted.display(); doubled=#doubled.display() #v(1em)]
#counted.update(0) #doubled.update(0)
#context disp-cnt()
#counted.update(5) #doubled.update(3)
#context disp-cnt()
#pause
#counted.update(n => n + 2) 
#doubled.update(n => n * 2)
#context disp-cnt()
```,
  before: show-code(```typ
  config-common(frozen-counters: (counted, doubled))
  ```),
  intro: [#v(-1em)Every subslide starts from the value the slide began with and replays the updates as written: a set, a step and a doubling.],
)

== The values after the last subslide

#demo(```typ
Counters: #context counted.get().first() and #context doubled.get().first().
```,
  after: compare(
    [7 and 6: the set, the step and the doubling are replayed as written.],
    [only updates that add the same amount on every subslide came out right. A set or a doubling drifted.],
  ),
)

== An update that needs a context has to be announced

#demo(
  ```typ
  #let size() = touying-notify-contextual-update(
    () => announced.update(int(text.size.pt())))
  #size()
  Counter: #context announced.get().first() \
  #pause
  Still: #context announced.get().first()
  ```,
  old-code: ```typ
  #let size() = context announced.update(int(text.size.pt()))
  #announced.update(0)
  #size()
  Counter: #context announced.get().first() \
  #pause
  Still: #context announced.get().first()
  ```,
  after: compare(
    [updates that need context can be announced and get replayed properly: *21 on every subslide*, and the next slide continues from 21.],
    [there is no `touying-notify-contextual-update`. Multiple Updates quickly fail to converge],
  ),
)

== `touying-select-real` queries only the real document

#if old [
  `touying-select-real` is new in 0.8.1: 0.8.0 has no hidden dry run.
  Compile without `old`.
] else {
  demo(```typ
  #context [
    `query(touying-select-real(heading))` finds
    #query(touying-select-real(heading)).len() headings.
  ]
  ```,
    after: compare(
      [`touying-select-real` selects what is in the document and leaves out what the hidden dry run holds, such as the heading copies of a frozen Theorion counter.],
      [there is no such function, because there is no dry run to leave out.],
    ),
  )
}

== Figures and equations are counted once, not per subslide

#demo(```typ
#counter(figure.where(kind: image)).update(0)
#counter(math.equation).update(0)
#figure(circle(radius: 3mm), caption: [First])
$ a = b $
#pause
#figure(circle(radius: 3mm), caption: [Second])
$ c = d $
```)

== The next slide continues the count

#demo(```typ
#figure(circle(radius: 3mm), caption: [Third])
$ e = f $
```,
  after: compare(
    [this figure is 3 and this equation is (3), on every subslide.],
    [the slide before counted its subslides again, so the numbers ran ahead.],
  ),
)

== A handout shows the numbers of the presentation

#demo(```typ
#counter(figure.where(kind: image)).update(0)
#counter(math.equation).update(0)
#figure(circle(radius: 3mm), caption: [A figure])
#pause
#figure(circle(radius: 3mm), caption: [Another figure])
```,
  intro: [Compile with `--input export-mode=handout` and compare with the presentation.],
  after: compare(
    [every page of the handout has the numbers of the same page in the presentation: the last page shows Figure 2.],
    [a handout counted each of its pages by itself, so a slide behind a skipped subslide started from a drifted number.],
  ),
)

== Some config fields can only be set in the setup show rule

`handout`, `export-mode`, `article-mode`, `show-notes-on-second-screen` and the
other fields that decide what the whole document is belong into the
`config-common` of the setup show rule, as in this document. Setting one with
`touying-set-config` or in the config of a slide is an error: _config field
`handout` may only be set in the setup show rule_.

#compare(
  [the compile stops with that error.],
  [the field was accepted but had no sensible effect. A slide with `handout: true` in a presentation broke the heading search of the later slides.],
)

== Counters in headers and footers are frozen as well

The `footer` of the theme in the setup show rule is a figure of its own kind:

#show-code(footer-code)

Its number stays the same on every subslide of a slide, and the next slide
continues from it.

#pause

Compare the footer on the two subslides.

#compare(
  [the footer figure has the same number on both subslides.],
  [the footer figure was counted once for every subslide.],
)

== Speaker notes do not take part in the numbering

#demo(```typ
#counter(figure.where(kind: image)).update(0)
#counter(math.equation).update(0)
#speaker-note[
  Equation $ n = m $ and
  #figure(circle(radius: 3mm), caption: [In the note])
]
This slide has the equation
$ k = l $
#pause
Second subslide.
```,
  before: show-code(```typ
  // setup show rule: notes on a second screen
  config-common(show-notes-on-second-screen: right)
  ```),
)

== The numbering continues as if the note was not there

#demo(```typ
$ o = p $
```,
  after: compare(
    [the equation on the slide before is (1) and this one is (2). The equation and the figure of the note are left out.],
    [the equation and the figure of a note were counted once for every subslide that shows the note, which moved the numbers of the slides behind it.],
  ),
)

== `slide-preamble` is run again

The gray line at the top of every slide in this document is the
`slide-preamble` of the setup config.

#compare(
  [the gray line is on every slide.],
  [`slide-preamble` was silently ignored, so the line is missing.],
)

== An outline lists the elements of an animated slide once, not per subslide

#demo(```typ
#figure([], kind: "demo", supplement: [Demo], caption: [First])
#pause
#figure([], kind: "demo", supplement: [Demo], caption: [Second])
#outline(title: none, target: figure.where(kind: "demo"))
```,
  after: compare(
    [each of the two figures is listed once.],
    [each figure was listed once for every subslide.],
  ),
)

#show: touying-set-config.with(defer: true, config-common(
  outline-only-on-last-subslide: false,
))

== `outline-only-on-last-subslide: false` lists every copy again

#demo(```typ
#figure([], kind: "copy", supplement: [Copy], caption: [First])
#pause
#figure([], kind: "copy", supplement: [Copy], caption: [Second])
#outline(title: none, target: figure.where(kind: "copy"))
```,
  before: show-code(```typ
  config-common(outline-only-on-last-subslide: false)
  ```),
  after: compare(
    [every copy is listed: four entries for two figures.],
    [every copy was always listed. There was no option to list each figure once.],
  ),
)

#show: touying-set-config.with(defer: true, config-common(
  outline-only-on-last-subslide: true,
))

== A recalled slide keeps its original numbers <recalled>

#demo(```typ
#counter(figure.where(kind: image)).update(0)
#counter(math.equation).update(0)
$ p = q $
#pause
$ r = s $
```)

== The slide after the original

#demo(```typ
$ t = u $
```,
  after: compare(
    [this equation is (3). The recall further down does not change the numbers after it.],
    [the recalled copy counted on, so the slides behind it were numbered higher.],
  ),
)

#touying-recall(<recalled>)

== The numbering continues after a recall

#demo(```typ
$ v = w $
```,
  before: show-code(```typ
  #touying-recall(<recalled>)
  ```),
  intro: [The recalled slide before this one shows its equations as they were the first time, (1) and (2), under the heading of the slide it copies and with the slide number of the original.],
  after: compare(
    [this equation is (4). The recalled pages change neither the equation counter nor the slide number.],
    [the recalled equations counted on, and every recalled page moved the following slide numbers up by one.],
  ),
)

== Animated labelled content can be recalled at a single subslide

#demo(```typ
#figure(
  [A figure that is animated #pause inside],
  caption: [Animated figure],
) <animated>
```)

== Recalling the first subslide

#if old [
  0.8.0 cannot recall a single subslide of animated labelled content. It fails
  with a message that the content has no subslide dimension. Compile without
  `old`.
] else {
  demo(```typ
  #touying-recall(<animated>, subslides: 1)
  ```,
    after: compare(
      [the figure as it looked on the first subslide, with the number it had there.],
      [an error: the content has no subslide dimension.],
    ),
  )
}

#show: touying-set-config.with(defer: true, config-store(
  header-right: self => box(
    width: 6cm,
    stroke: gray,
    inset: 3pt,
    utils.display-current-short-heading(self: self, level: 2),
  ),
))

== A heading label is no longer turned into a short heading <section:my-section>

The box in the top right shows the short heading of this slide. The heading has
the label `section:my-section`.

#compare(
  [the box shows the heading as it is.],
  [the label was turned into the short heading `My Section`.],
)

#show: touying-set-config.with(defer: true, utils.merge-dicts(
  label-conversion(auto),
))

== A short heading from the label is opt-in <section:other-section>

With `convert-label-to-short-heading: auto` in `config-methods`, the box in the
top right shows the short heading made from the label.

#compare(
  [the box shows `Other Section`, made from the label.],
  [the same: this was the default.],
)

#show: touying-set-config.with(defer: true, utils.merge-dicts(
  label-conversion(none),
  config-store(header-right: self => self.info.logo),
))

= New features

== Speaker notes keep their content in the pdfpc metadata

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
  [the metadata holds the content of the note as `body`, next to the plain text in `v`.],
  [only the text `v` was stored, so nothing could be typeset from it.],
)

== `touying-reduce` can wrap a function

#if old [
  0.8.0 cannot wrap a function with `touying-reduce`. It fails with a message
  that it needs a module. Compile without `old`.
] else [
  #let box-with-pause = touying-reduce.with(block.with(stroke: 1pt, inset: 8pt))

  #box-with-pause[
    A block that `touying-reduce` wraps. #pause
    Its body is animated like any other slide content.
  ]

  #compare(
    [`#pause` works inside the body of the wrapped function.],
    [only packages could be wrapped, and a `#pause` inside a function failed with `Unsupported mark`.],
  )
]

== A heading that is far too long for narrow places such as a header #if not old [#short-heading[Long title]]

#if old [
  `short-heading` is new in 0.8.1. Compile without `old`.
] else [
  Three boxes show the heading of this slide: `display-current-heading` in 6 cm
  and in 25 cm, and `display-current-short-heading` in 6 cm.

  #box(width: 6cm, stroke: gray, utils.display-current-heading(level: 2))

  #box(width: 25cm, stroke: gray, utils.display-current-heading(level: 2))

  #box(width: 6cm, stroke: gray, utils.display-current-short-heading(level: 2))

  #compare(
    [`display-current-heading` uses the short version only where the long heading does not fit, here in the 6 cm box. `display-current-short-heading` always uses it.],
    [a short version could only come from a heading label.],
  )
]

== A label after `alert[..]` is attached to the element

#if old [
  In 0.8.0 Typst dropped a label after a `touying-fn-wrapper-raw` call and
  warned about it. Compile without `old`.
] else [
  #alert[This text is marked.] <marked>

  #context [The label is found by a query: #query(<marked>).len() element.]

  #compare(
    [a query finds the label.],
    [Typst dropped the label and warned about it.],
  )
]
