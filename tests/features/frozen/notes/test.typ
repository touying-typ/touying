// The footnotes, block equations, figures and headings of a speaker note keep
// their numbers in the panel and leave the counters of the slides alone, however
// they are made: in the note, in a `context`, by a Theorion theorem and proof, by a
// note-style citation, with a numbering of the note's own or none. The heading of
// a note is of level 4, below the level of the slide headings, so a counted one
// would show as a fourth level behind it, and it has no number. The notes stand
// before and behind animated slides, next to an announcement and on a slide whose
// body is laid out as a whole page (`breakable: false`), and the deck has to
// settle in the layout passes of a deck without notes. A note may change a counter
// that is not frozen. The slides read the counters where they start. The test runs
// under promoted warnings.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *
#import "@preview/theorion:0.6.0": *
#import cosmos.clouds: *

#let c = counter("c")
#let other = counter("other")
#set math.equation(numbering: "(1)")
#set figure(numbering: "1")
#set heading(numbering: "1.1")
#set cite(style: "chicago-notes")
#show: show-theorion
#show: simple-theme.with(
  aspect-ratio: "16-9",
  footer: [Footer#footnote[in the footer]],
  config-common(
    show-notes-on-second-screen: bottom,
    reset-footnote-number-per-slide: false,
    frozen-counters: (c,),
  ),
)

#let check-start(equations, figures, footnotes, steps) = context {
  assert.eq(counter(heading).get(), (1, 1))
  assert.eq(counter(math.equation).get().first(), equations)
  assert.eq(counter(figure.where(kind: image)).get().first(), figures)
  assert.eq(counter(footnote).get().first(), footnotes)
  assert.eq(c.get().first(), steps)
  [#metadata(none)<checked>]
}

= Top

#slide[
  == Slide
  #check-start(0, 0, 0, 0)
  One $ a $ #footnote[one]
  #figure(rect(), caption: [slide figure])
  #speaker-note[
    A note with $ q $ #footnote[in the note] and an inline $x$
    #heading(level: 4, outlined: false)[In the note]
    #figure(rect(), caption: [in the note])
    #context [A context $ q_c $ #figure(rect(), caption: [in a context])]
    #figure(rect(), numbering: none, caption: [not numbered])
    #figure(table[a], caption: [a table])
    #figure(raw("x"), caption: [a raw])
  ]
]

#slide[
  #check-start(1, 1, 2, 0)
  #touying-notify-contextual-update(() => c.update(n => n + 1))
  Two $ b $ #pause
  #figure(rect(), caption: [two #footnote[in the caption]]) #pause
  Three
  #speaker-note[
    Note two $ m $
    #[#set heading(numbering: "A.")
      #heading(level: 4, outlined: false)[Numbered by the note]]
    #[#set math.equation(numbering: "[1]")
      $ m_2 $]
    #[#set math.equation(numbering: none)
      $ m_3 $]
    #other.step()
  ]
]

#slide[
  #check-start(2, 2, 4, 1)
  Static, without a note #footnote[three]
]

#slide(config: config-common(breakable: false))[
  #check-start(2, 2, 6, 1)
  Four #pause $ d $ #pause
  #speaker-note[
    #figure(figure(rect(), caption: [inner]), caption: [outer]) #footnote[deep]
    $ e $ $ f $
    #theorem[A theorem $ g $]
    #proof[A proof $ h $]
    A citation @knuth
  ]
  #pause
  Last of four #footnote[four]
]

#slide[
  #check-start(3, 2, 8, 1)
  Last
  // One check on every subslide: 1 + 3 + 1 + 4 + 1.
  #context assert.eq(query(<checked>).len(), 10)
]

#hide(bibliography(bib-knuth))
