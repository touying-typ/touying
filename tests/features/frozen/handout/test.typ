// A handout is the presentation with the pages that are not selected taken out,
// so every page shows what the same page of the presentation shows, and the slide
// behind a slide whose last subslide is not shown starts from where the
// presentation leaves it. One deck with a selection per slide: all subslides, the
// last one, the first one only, the first and the last, from the second on, and
// all but the last one, a recall of a slide on another subslide than the handout
// shows, and slides that follow them. Every shown page records the counters and
// the state at its end, the records are compared with what the same pages of the
// presentation hold, which were worked out by compiling the deck as a
// presentation (`handout: false`) and are written down below. The recalled page
// goes back in time to the page it shows, so it holds the same numbers as that
// page, and the pages after it hold what the presentation holds without the
// recall.
//
// The slides at the end have a footer that makes an equation, a note whose panel
// is on the second screen, a heading in the preamble of the slide, a first
// subslide that runs over two pages, and a counter that the slide does not
// freeze. The equations in the panels and in the footers are compared as well.
//
// With `outline-only-on-last-subslide`, which is on by default, the outlines of the figures and of the
// equations list an element of a slide once, as all but the last page that a
// handout shows of a slide are copies: a figure of a slide with two shown pages
// is made twice and listed once, also when it is covered on one of them, and
// the equation of a slide with one shown page is listed. A recalled page is a
// copy as well. The outlines are on the last slide and see the slides before it.
//
// Compile-only: it fails on a wrong number, on Typst's "did not converge", and on
// the check of touying that a slide ends with the values of its dry run, under
// `tt run --warnings promote`, which CI runs for the tests of this folder.

#import "/lib.typ": *
#import themes.simple: *

#let c = counter("handout-c")
#let s = state("handout-s", 0)

// What the end of a page holds: equations, image figures, footnotes, the
// headings, a counter and a state.
#let record() = context [#metadata((
  counter(math.equation).get().first(),
  counter(figure.where(kind: image)).get().first(),
  counter(footnote).get().first(),
  counter(heading).get(),
  c.get().first(),
  s.get(),
))<handout-record>]
// Records on subslide `k` only, with what the slide has made up to its step `k`.
// The later steps are on that page too, covered, and come after the record in
// the document, so it does not see them.
#let rec(k) = only(k, record())

// (equations, figures, footnotes, headings, counter, state), one per shown page.
#let expected = (
  (1, 0, 0, (0,), 1, 1),
  (2, 1, 1, (0,), 1, 1),
  (4, 1, 1, (0,), 2, 1),
  (5, 2, 1, (0,), 3, 1),
  (5, 2, 1, (0,), 3, 1),
  (8, 2, 2, (0,), 10, 101),
  (10, 2, 3, (0, 0, 1), 10, 101),
  (12, 2, 3, (0, 0, 1), 20, 101),
  (13, 3, 3, (0, 0, 1), 20, 101),
  (14, 3, 3, (0, 0, 1), 20, 101),
  (15, 3, 3, (0, 0, 1), 20, 101),
  (18, 3, 3, (0, 0, 2), 30, 101),
  (20, 3, 3, (0, 0, 2), 30, 101),
  (23, 3, 3, (0, 1), 30, 101),
  (27, 3, 3, (0, 1), 30, 101),
)

#let check() = context {
  let found = query(<handout-record>).map(record => record.value)
  assert.eq(found.len(), expected.len(), message: "one record per shown page")
  // The equations in the panels of the notes and in the footers, as in the
  // presentation: behind the equations of their pages.
  assert.eq(
    query(<handout-panel>).map(panel => panel.value),
    (22, 29),
    message: "the panel of the note",
  )
  assert.eq(
    query(<handout-footer>).map(footer => footer.value),
    (22, 25, 29),
    message: "the footers",
  )
  for (position, value) in found.enumerate() {
    assert.eq(
      value,
      expected.at(position),
      message: "page "
        + str(position + 1)
        + " of the handout holds "
        + repr(value),
    )
  }
}

// What the outlines select, recorded by a rule outside of the slides, which sees
// an outline after the option has changed its target.
#show outline: it => {
  [#metadata(it.target)<outline-target>]
  it
}
#let outline-check() = context {
  let named(kind, name) = it => (
    it.func() == kind
      and (if kind == figure { it.caption.body.text } else { it.body.text })
        == name
  )
  let counts(kind, name) = (
    query(kind).filter(named(kind, name)).len(),
    query(<outline-target>)
      .map(it => query(it.value))
      .flatten()
      .filter(named(kind, name))
      .len(),
  )
  // Shown on both pages of its slide, and revealed on the second one.
  assert.eq(counts(figure, "b"), (2, 1), message: "figure b")
  // Shown on the second and the third page of its slide, and revealed on the
  // third one: the covered figure is a copy too.
  assert.eq(counts(figure, "n"), (2, 1), message: "figure n")
  // The first page of its slide, and the recalled page of it: the recall is a
  // copy.
  assert.eq(counts(figure, "f"), (2, 1), message: "figure f")
  // The only page of its slide is not a copy.
  assert.eq(counts(math.equation, "d"), (1, 1), message: "equation d")
}

#set math.equation(numbering: "(1)")
#set heading(numbering: "1.1.1")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    handout: true,
    show-notes-on-second-screen: right,
    reset-footnote-number-per-slide: false,
    frozen-counters: (c,),
    frozen-states: (s,),
  ),
)

#let figure-of(name) = figure(rect(width: 1cm, height: 3mm), caption: [#name])

// All subslides: every page ends where the presentation page does.
#slide(config: config-common(handout-subslides: "1-"))[
  $ a $ #c.step() #s.update(v => v + 1)
  #rec(1)
  #pause
  $ b $ #figure-of("b") word#footnote[b]
  #rec(2)
]

// The last subslide, which is the default: its page is the only one of the slide.
#slide[
  $ d $
  #rec(1)
  #pause
  $ e $ #c.step()
  #rec(2)
]

// The first subslide only: the next slide starts from the last of three.
#slide(config: config-common(handout-subslides: 1))[
  $ f $ #figure-of("f") #c.step()
  #rec(1)
  #pause
  $ g $ word#footnote[g] #s.update(v => v + 100)
  #rec(2)
  #pause
  $ h $ #c.update(10)
  #rec(3)
] <third>

// The third subslide of that slide, which the handout shows as its first: the
// pages differ, and what follows starts from where the presentation leaves it.
#touying-recall(<third>, subslides: 3)

// The first and the last, with a heading in the middle, which is hidden on the
// first page and counts there.
#slide(config: config-common(handout-subslides: (1, 3)))[
  $ i $
  #rec(1)
  #pause
  #heading(level: 3)[Hd]
  $ j $
  #rec(2)
  #pause
  $ k $ word#footnote[k]
  #rec(3)
]

// From the second subslide on, which starts neither at the first one nor ends
// anything the last page does not.
#slide(config: config-common(handout-subslides: "2-"))[
  $ l $
  #rec(1)
  #pause
  $ m $ #c.update(n => n * 2)
  #rec(2)
  #pause
  $ n $ #figure-of("n")
  #rec(3)
]

// All but the last: the heading of the last subslide only exists there.
#slide(config: config-common(handout-subslides: (1, 2)))[
  $ o $
  #rec(1)
  #pause
  $ p $
  #rec(2)
  #pause
  $ q $ #c.step()
  #only(3)[#heading(level: 3)[Hq]]
  #rec(3)
]

// A slide that does not freeze the counter, which then moves on every subslide
// of the presentation. The handout shows the last one, and the slide behind it
// still starts from where the presentation leaves the counter.
#slide(config: config-common(frozen-counters: ()))[
  #c.step()
  #pause
  #c.step()
  #pause
  #c.step()
]

// The first subslide only, which runs over two pages: what the second page makes
// counts after the first one, and the slide ends once, on the second.
#slide(config: config-common(handout-subslides: 1))[
  $ k $
  #block(width: 1cm, height: 10cm, fill: gray)
  #block(width: 1cm, height: 10cm, fill: gray)
  $ y $
  #rec(1)
  #pause
  $ "y2" $
  #rec(2)
]

// What the panel of a note and the footer hold, the number of an equation in
// them.
#let note-record() = context [#metadata(
  counter(math.equation).get().first(),
)<handout-panel>]
#let footer-record() = context [#metadata(
  counter(math.equation).get().first(),
)<handout-footer>]
#let footer = [$ f $ #footer-record()]

// The footer and the panel of a note make an equation, which are numbered behind
// the equations of the page and before the next page starts.
#touying-set-config(
  config-store(footer: footer) + config-common(handout-subslides: 1),
)[
  #slide[
    $ t $
    #speaker-note[$ q $ #note-record()]
    #rec(1)
    #pause
    $ u $
    #rec(2)
  ]

  // The heading of the slide is in its preamble, and counts for the slides behind
  // it.
  == Heading
  $ v $
  #rec(1)
  #pause
  $ w $
  #rec(2)
]

// The slide that has to start from what the presentation holds behind the one
// whose last subslide is not shown. It holds the checks.
#slide[
  $ r $
  #rec(1)
  #pause
  $ s $
  #rec(2)
  #check()
  #[
    #set text(size: 4pt)
    #outline(target: figure, title: none)
    #outline(target: math.equation, title: none)
  ]
  #outline-check()
]

// The last slide of the document does not show its last subslide either: its
// footer and its panel count from the page that is shown.
#touying-set-config(
  config-store(footer: footer) + config-common(handout-subslides: 1),
)[
  #slide[
    $ z $
    #speaker-note[#note-record()]
    #pause
    #only(2)[$ "z2" $]
  ]
]
