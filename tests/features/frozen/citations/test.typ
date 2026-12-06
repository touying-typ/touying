// A note-style citation, like the CSL style "chicago-notes", makes a footnote that
// Typst only creates once the bibliography has been laid out, later than an
// ordinary footnote, and the footnote numbering continues across the slides. The
// deck then needs all five layout passes that Typst makes. Touying rewinds the
// footnote counter on a later subslide by taking back the footnotes of the
// subslide before, which the document has as soon as Typst made them.
//
// This is a compile-only tytanic test without `ref/*.png`. The records of the
// other tests of this folder lag one pass behind, which a deck that needs all five
// cannot afford, so every check is a live one that only warns, and only warnings of
// the last pass are reported. The test fails if the compile emits any warning, a
// wrong number, the check of touying that a slide ends with the footnote counter
// that its dry run has, or Typst's own "did not converge". That only holds under
// `tt run --warnings promote`, which CI runs for the tests of this folder.
//
// The scenarios "page" and "overflow" come first, on slides of their own, as they
// need a header and a footer of their own and count the equations and figures too.
// The scenario "citations" comes behind them and starts the footnotes again.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *
#import "/src/extern.typ": warning

#set cite(style: "chicago-notes")
#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    show-notes-on-second-screen: right,
    reset-footnote-number-per-slide: false,
  ),
)

// Small enough that the slides fit on their page, apart from the one that has
// lines to spare.
#set text(size: 14pt)

#let equations = counter(math.equation)
#let images = counter(figure.where(kind: image))
#let footnotes = counter(footnote)

// What the footnote counter has to be here, on every subslide of the slide.
#let expect(number) = context {
  let value = counter(footnote).get().first()
  if value != number {
    warning(
      "the footnote counter is "
        + str(value)
        + " where "
        + str(number)
        + " was expected",
    )
  }
}

// Scenario "page", two slides: Typst lays out the header of every page before its
// body and the footer after it. The header shows the title of the slide, with a
// note-style citation that makes a footnote, and so does the panel of the speaker
// notes behind the footer. The footer makes a figure, an equation and a footnote.
// Every slide counts each once, on every subslide.
#let expect-page(place, offset) = context {
  // The slides of the scenario are the first of the document.
  let slide = utils.slide-counter.get().first() - 1
  let expected = (
    equations: slide,
    images: slide,
    footnotes: 3 * slide + offset,
  )
  let found = (
    equations: equations.get().first(),
    images: images.get().first(),
    footnotes: footnotes.get().first(),
  )
  if found != expected {
    warning(
      "scenario \"page\", slide "
        + str(slide)
        + ": the "
        + place
        + " has "
        + repr(found)
        + " where "
        + repr(expected)
        + " was expected",
    )
  }
}
#touying-set-config(
  config-common(reset-footnote-number-per-slide: false)
    + config-store(
      header: self => {
        expect-page("header", 0)
        utils.display-current-heading(level: 2)
      },
      footer: self => {
        expect-page("footer", 1)
        figure(rect(width: 6mm, height: 2mm))
        $ f $
        [Note#footnote[In the footer]]
      },
      subslide-preamble: none,
    ),
)[
  #for slide in range(2) {
    [== Page #slide @knuth]
    expect-page("body", 1)
    [Subslide one]
    pause
    [Subslide two]
  }
]

// Scenario "overflow", one slide after "page": a subslide that runs onto a second
// page has its header there too. That header neither restarts the footnotes, as
// `reset-footnote-number-per-slide` does at the start of a slide, before its
// header, nor rewinds them, as the start of a later subslide does.
#let expect-footnotes(place, expected) = context {
  let found = footnotes.get().first()
  if found != expected {
    warning(
      "scenario \"overflow\": the "
        + place
        + " has "
        + str(found)
        + " footnotes where "
        + str(expected)
        + " were expected",
    )
  }
}
#touying-set-config(
  config-common(reset-footnote-number-per-slide: true)
    + config-store(
      header: [Header#footnote[In the header]],
      footer: none,
      subslide-preamble: none,
    ),
)[
  == Overflow
  #expect-footnotes("first page", 1)
  One#footnote[In the body]
  #only(2)[
    #for line in range(32) [Line #line \ ]
    #expect-footnotes("second page", 3)
  ]
]

// Scenario "citations". A slide before the citations starts the count, so that
// the change of the counter is not in a slide that has a citation itself.
== Start

#counter(footnote).update(0)

== One

#expect(0)
A citation @knuth
#pause
and more.

== Two

#expect(1)
A citation @knuth and a footnote#footnote[plain]
#pause
and more.

// The footnote behind the pause is covered on the first subslide, which makes a
// step of the counter and a marker of the same width.
== Three

#expect(3)
A citation @knuth
#pause
and a footnote that is covered at first#footnote[covered]

== Four

#expect(5)
Nothing new
#pause
and more.

#place(hide(bibliography(bib-knuth, title: none)))
