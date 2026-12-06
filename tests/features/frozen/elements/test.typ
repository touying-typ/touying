// The counters of equations, figures and footnotes are counted from the real
// document, so what a slide shows of them, the slide's own changes to them in
// every order, and the elements that a `context` makes have to be replayed as
// the document has them.
//
// One deck of eight animated slides carries every scenario. Scenarios that use
// the same counter take turns: each starts its counters again at 0 in its first
// slide and writes records of its own group, numbered from its own first slide.
// Scenarios on different counters (equations, images, tables, footnotes, and
// figures of the kinds raw, "algorithm" and "diagram") run side by side on the
// same slides. The scenarios "page" and "overflow" come before the deck, on
// slides of their own, as they need a header and a footer of their own.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *
#import "/src/extern.typ": warning

#let bib-data = bytes(
  "@book{knuth, author={Knuth}, title={The Art}, publisher={P}, year={1968}}",
)

// A figure of a kind of its own is frozen when its counter is listed. Raw and
// "diagram" figures give scenarios a counter of their own.
#let algorithms = counter(figure.where(kind: "algorithm"))
#let diagrams = counter(figure.where(kind: "diagram"))
#let raws = counter(figure.where(kind: raw))
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    show-notes-on-second-screen: right,
    frozen-counters: (algorithms, diagrams, raws),
  ),
)
#set math.equation(numbering: "(1)")
#set cite(style: "chicago-notes")
// Small enough that every dense slide fits on its page.
#set text(size: 14pt)
#show figure: set block(above: 2pt, below: 2pt)

#let equations = counter(math.equation)
#let images = counter(figure.where(kind: image))
#let tables = counter(figure.where(kind: table))
#let footnotes = counter(footnote)
#let double(item) = item.update(n => n * 2)
#let restart(..items) = for item in items.pos() { item.update(0) }

#let picture = figure(rect(width: 6mm, height: 2mm))
#let algorithm = figure(
  rect(width: 6mm, height: 2mm),
  kind: "algorithm",
  supplement: [Algorithm],
)
#let diagram = figure(
  rect(width: 6mm, height: 2mm),
  kind: "diagram",
  supplement: [Diagram],
)
#let listing = figure(raw("x", block: true))

#let framed(body) = context {
  let width = measure(body).width
  block(stroke: 0.5pt, inset: 2pt, width: width + 4pt, body)
}

// Scenario "page", three slides before the deck: Typst lays out the header of
// every page before its body and the footer after it. The header shows the title
// of the slide, with a note-style citation that makes a footnote, and so does the
// panel of the speaker notes behind the footer. The footer makes a figure, an
// equation and a footnote. Every slide counts each once, on every subslide.
// Note-style citations need all five layout passes, which the records of the
// other scenarios lag one behind, so this one checks live: a wrong number warns,
// and only the warnings of the last pass are reported. The test fails on any
// warning only under `tt run --warnings promote`.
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
        picture
        $ f $
        [Note#footnote[In the footer]]
      },
      subslide-preamble: none,
    ),
)[
  #for slide in range(3) {
    [== Page #slide @knuth]
    expect-page("body", 1)
    [Subslide one]
    pause
    [Subslide two]
  }
]

// Scenario "overflow", one slide after "page": a subslide that runs onto a
// second page has its header there too. That header neither restarts the
// footnotes, as `reset-footnote-number-per-slide` does at the start of a slide,
// before its header, nor rewinds them, as the start of a later subslide does.
// Checked live, like "page".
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
  config-store(
    header: [Header#footnote[In the header]],
    footer: none,
    subslide-preamble: none,
  ),
)[
  == Overflow
  #expect-footnotes("first page", 1)
  One#footnote[In the body]
  #for line in range(24) [Line #line \ ]
  #expect-footnotes("second page", 3)
  #pause
  Two
]

// Scenario "order", slides 0 to 3: an operation behind an element works on the
// count that includes the element, one before it does not. Every kind of element
// is tried with the change behind it and with elements on both sides of it.
#let build-order(slide) = if slide < 4 {
  if slide == 0 { restart(equations, raws) }
  // The change behind the element.
  $ a $
  double(equations)
  // Elements on both sides.
  listing
  double(raws)
  listing
  // Footnotes on both sides, and the change last.
  [One#footnote[first]]
  double(footnotes)
  [Two#footnote[second]]
  double(footnotes)
  context build-record(
    slide,
    (
      equations: equations.get().first(),
      raws: raws.get().first(),
      footnotes: footnotes.get().first(),
    ),
    group: "order",
  )
}

// Scenario "kinds apart", slides 0 and 1: a figure whose kind is not given takes
// it from its body, a table is a table and anything else a picture, and a figure
// of a kind of our own is counted by its own counter once it is frozen. The dry
// run holds no body, so it has to work the kind out before the body is gone.
#let build-kinds-apart(slide) = if slide < 2 {
  if slide == 0 { restart(images, tables, algorithms) }
  picture
  figure(table[Cell])
  algorithm
  context build-record(
    slide,
    (
      image: images.get().first(),
      table: tables.get().first(),
      algorithm: algorithms.get().first(),
    ),
    group: "kinds-apart",
  )
}

// Scenario "own changes", slides 2 to 4: an operation that is not a step has to
// be replayed too, not only the steps of the elements. A set to a number before
// an equation is in "next to a context".
#let build-own-changes(slide) = if 2 <= slide and slide < 5 {
  let slide = slide - 2
  if slide == 0 { restart(algorithms) }
  double(algorithms)
  algorithm
  context build-record(slide, algorithms.get().first(), group: "own-changes")
}

// Scenario "kind from the body", slides 2 to 4: the kind comes from the first
// image, table or raw element anywhere in the body. A table inside an `align` is
// a table figure. Each slide has one such figure, then sets the image counter,
// then makes an image in a `context`. If the table were taken for an image, the
// slide would seem to show the one image that the document has, and the step of
// the image in the `context` would land before the set instead of behind it. The
// dry run guesses the kind itself for the preamble of a slide, which slide 3
// gets a table figure in, see `kind-preamble`.
#let build-kind-from-the-body(slide) = if 2 <= slide and slide < 5 {
  let slide = slide - 2
  if slide == 0 { restart(images, tables) }
  // What the previous slide ended with, and the preamble, on both subslides.
  context build-record(
    slide,
    (images: images.get().first(), tables: tables.get().first()),
    group: "kind-from-the-body",
  )
  figure(align(center, table[a]))
  images.update(10)
  context picture
}
#let kind-preamble = config-common(
  slide-preamble: figure(align(center, table[b])),
)

// Scenario "notes", slides 1 to 3: a speaker note is not part of the slide, and
// neither are its equations and figures: they leave the counters of the slides
// alone, on every subslide. The note is shown once for every subslide, outside
// the slide that the dry run holds. The records of "order", "kinds apart" and
// "kind from the body" count the equations and images of these slides.
#let build-notes(slide) = if 1 <= slide and slide < 4 {
  speaker-note[$ n = 1 $ #figure(rect(width: 1cm), caption: [In a note])]
}

// Scenario "next to a context", slides 4 to 7: what the content of the slide
// shows is replayed as it is written, a set to a number too. The elements that a
// `context` makes, in a helper that needs one (a box as wide as its content), are
// counted in the document and added after the slide's own changes to the
// counter, so the equation in the box counts after the set to 10.
#let build-next-to-a-context(slide) = if 4 <= slide {
  let slide = slide - 4
  equations.update(10)
  $ a $
  framed[$ b $]
  context build-record(
    slide,
    equations.get().first(),
    group: "next-to-a-context",
  )
}

// Scenario "inside a context", slides 4 to 7: figures and footnotes made in a
// `context` are not in the content of a slide, so the dry run cannot see them.
// They are counted by measuring the counter around the last subslide instead.
// The equation in a `context` is in "next to a context".
#let build-inside-a-context(slide) = if 4 <= slide {
  let slide = slide - 4
  if slide == 0 { restart(raws) }
  framed(listing)
  framed[Note#footnote[A note.]]
  context build-record(
    slide,
    (figure: raws.get().first(), footnote: footnotes.get().first()),
    group: "inside-a-context",
  )
}

// Scenario "among changes", slides 5 to 7: elements that a `context` makes stand
// among the slide's own changes to the counter, and the document knows where. A
// change behind an element works on the count that includes it, one before it
// does not, whether the element is shown or made in a `context`. The slide has
// both orders, each on a counter of its own.
#let build-among-changes(slide) = if 5 <= slide {
  let slide = slide - 5
  if slide == 0 { restart(images, tables) }
  // What the previous slides ended with, on both subslides.
  context build-record(
    slide,
    (images: images.get().first(), tables: tables.get().first()),
    group: "among-changes",
  )
  // Shown, then the change, then made in a `context`.
  picture
  double(images)
  framed(picture)
  // Made in a `context`, then the change, then shown.
  framed(figure(table[a]))
  double(tables)
  figure(table[a])
}

// Scenario "behind", slides 5 to 7: a closure announced with
// `touying-notify-contextual-update` changes the counter that the figures of the
// slide count in. The change is hidden in a `context`, so touying cannot tell
// where it stands among the figures and puts their steps behind it. A change that
// adds the same amount wherever it stands does not mind.
#let build-behind(slide) = if 5 <= slide {
  let slide = slide - 5
  if slide == 0 { restart(algorithms) }
  context build-record(slide, algorithms.get().first(), group: "behind")
  algorithm
  touying-notify-contextual-update(() => algorithms.update(n => n + 10))
}

// Scenario "freeze nothing", slides 4 to 7 and a slide between 5 and 6 that does
// not freeze: such a slide changes the counters on every subslide, as Typst
// does, and elements that a `context` makes are among those changes. The dry run
// counts them in the document over all subslides of the slide, so the slide
// after it starts from what the document has. Slide 7 has no slide behind it, so
// it shows that the dry run reaches the end of the deck.
#let build-freeze-nothing(slide) = if 4 <= slide {
  let slide = slide - 4
  // What the slide before it ended with.
  context build-record(slide, diagrams.get().first(), group: "freeze-nothing")
  diagram
}

// The checks query the records of the whole document. They stand on the last
// subslide, as anything between slides would take a page of its own.
#let checks = {
  check-records(
    slide => (
      equations: get-value-after(n => (n + 1) * 2, 0, slide),
      raws: get-value-after(n => (n + 1) * 2 + 1, 0, slide),
      // The footnote counter starts again with every slide.
      footnotes: (((0 + 1) * 2) + 1) * 2,
    ),
    (2,) * 4,
    group: "order",
  )
  check-records(
    slide => (image: slide + 1, table: slide + 1, algorithm: slide + 1),
    (2,) * 2,
    group: "kinds-apart",
  )
  check-records(
    slide => get-value-after(n => n * 2 + 1, 0, slide),
    (2,) * 3,
    group: "own-changes",
  )
  check-records(
    // Slide 1 starts with the table figure of its preamble.
    slide => (
      images: if slide == 0 { 0 } else { 11 },
      tables: (0, 2, 3).at(slide),
    ),
    (2,) * 3,
    group: "kind-from-the-body",
  )
  check-records(slide => 12, (2,) * 4, group: "next-to-a-context")
  check-records(
    slide => (figure: slide + 1, footnote: 1),
    (2,) * 4,
    group: "inside-a-context",
  )
  check-records(
    slide => (
      images: get-value-after(n => (n + 1) * 2 + 1, 0, slide - 1),
      tables: get-value-after(n => (n + 1) * 2 + 1, 0, slide - 1),
    ),
    (2,) * 3,
    group: "among-changes",
  )
  check-records(slide => 11 * slide, (2,) * 3, group: "behind")
  check-records(
    // One diagram on each frozen slide, four on the slide that does not freeze.
    slide => (0, 1, 6, 7).at(slide),
    (2,) * 4,
    group: "freeze-nothing",
  )
  // For the citations of "page".
  place(hide(bibliography(bib-data, title: none)))
}

#for slide-number in range(8) {
  slide(config: if slide-number == 3 { kind-preamble } else { (:) })[
    == Slide #slide-number
    #build-order(slide-number)
    #build-kinds-apart(slide-number)
    #build-own-changes(slide-number)
    #build-kind-from-the-body(slide-number)
    #build-notes(slide-number)
    #build-next-to-a-context(slide-number)
    #build-inside-a-context(slide-number)
    #build-among-changes(slide-number)
    #build-behind(slide-number)
    #build-freeze-nothing(slide-number)
    #pause
    Subslide two
    #if slide-number == 7 { checks }
  ]
  // Two diagrams on both of its subslides, one of them made in a `context`.
  if slide-number == 5 {
    slide(config: config-common(enable-frozen-states-and-counters: false))[
      #diagram
      #context diagram
      #pause
      Two
    ]
  }
}
