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
// is the exception: it holds the numbers of the page that the handout shows, and
// only the pages after it hold what the presentation does.
//
// Compile-only: it fails on a wrong number, on Typst's "did not converge", and on
// the check of touying that a slide ends with the values of its dry run, under
// `tt run --warnings promote`, which CI runs for the tests of this folder.

#import "/lib.typ": *
#import themes.simple: *

#let c = counter("handout-c")
#let s = state("handout-s", 0)

// What the end of a page holds: equations, image figures, footnotes, the level 3
// of the headings, a counter and a state.
#let record() = context [#metadata((
  counter(math.equation).get().first(),
  counter(figure.where(kind: image)).get().first(),
  counter(footnote).get().first(),
  counter(heading).get().last(),
  c.get().first(),
  s.get(),
))<handout-record>]
// Records on subslide `k` only, with what the slide has made up to its step `k`.
// The later steps are on that page too, covered, and come after the record in
// the document, so it does not see them.
#let rec(k) = only(k, record())

// (equations, figures, footnotes, headings, counter, state), one per shown page.
#let expected = (
  (1, 0, 0, 0, 1, 1),
  (2, 1, 1, 0, 1, 1),
  (3, 1, 1, 0, 2, 1),
  (5, 1, 1, 0, 11, 5),
  (6, 2, 1, 0, 12, 5),
  (9, 3, 2, 0, 13, 105),
  (12, 3, 3, 0, 13, 205),
  (14, 3, 4, 1, 13, 205),
  (16, 3, 4, 1, 26, 205),
  (17, 4, 4, 1, 26, 205),
  (18, 4, 4, 1, 26, 205),
  (19, 4, 4, 1, 26, 205),
  (22, 4, 4, 2, 27, 205),
)


#let check() = context {
  let found = query(<handout-record>).map(record => record.value)
  assert.eq(found.len(), expected.len(), message: "one record per shown page")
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

#set math.equation(numbering: "(1)")
#set heading(numbering: "1.1.1")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    handout: true,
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
  #pause
  $ c $ #c.step()
  #rec(3)
]

// The last subslide, which is the default.
#slide[
  $ d $ #c.update(10)
  #rec(1)
  #pause
  $ e $ #c.step() #s.update(v => v * 5)
  #rec(2)
]

// The first subslide only: the next slide starts from the last of three.
#slide(config: config-common(handout-subslides: 1))[
  $ f $ #figure-of("f") #c.step()
  #rec(1)
  #pause
  $ g $ word#footnote[g]
  #rec(2)
  #pause
  $ h $ #s.update(v => v + 100)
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

// The slide that has to start from what the presentation holds behind the one
// whose last subslide is not shown. It holds the check, as anything behind the
// last slide would be a slide of its own.
#slide[
  $ r $
  #rec(1)
  #pause
  $ s $
  #rec(2)
  #check()
]
