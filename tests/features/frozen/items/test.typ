// Any counter or state that a deck freezes, and the numbering in force at a
// slide. One deck carries every item in parallel: on every slide the custom
// counters and states change in their own ways, and the same slides count
// equations, figures of both kinds, footnotes, citations and headings. Every
// item has its own record group, so one wrong item does not move another, and
// every record is made at the start of a slide, where every subslide has to
// hold the value the slide began with. The slides differ in what else they
// test: static slides first, a slide with several subslides, slides that freeze
// less or nothing, slide preambles, recalled pages, list items that change a
// counter around a pause, and numbering set by a set rule between slides, by
// `setting` and by a show-set rule. The document ends with numbered headings and
// unnumbered equations, which is not what most slides have, so a dry run that
// reads the numbering at its own place is wrong.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#let doubling = counter("doubling")
#let capped = counter("capped")
#let formula = counter("formula")
#let log = state("log", "")
#let entries = state("entries", [])
#let book = state("book", (n: 0))
#let seen = state("seen", ())
#let unseen = counter("unseen")
#let frozen-steps = counter("frozen-preamble-steps")
#let steps = counter("preamble-steps")
#let hook = state("hook", x => x)
#let table-hook = state("table-hook", (run: x => x, calls: 0))
#let swap = state("swap", x => x)
#let listed = counter("listed")

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    frozen-counters: (doubling, capped, formula, unseen, frozen-steps, listed),
    frozen-states: (log, entries, book, seen, hook, table-hook, swap),
    reset-footnote-number-per-slide: false,
    show-bibliography-as-footnote: true,
  ),
)
#set text(size: 9pt)

// Every custom item, how it starts and how a slide changes it. None of the
// changes is a step: starting a subslide over means getting the value the slide
// began with, as no difference can be undone. A doubling carries any error into
// every slide behind it. A capped change flattens out, which no rewind that
// works out what a subslide did can follow. A string and content have no
// difference at all, a dictionary is built anew and gains a key, and a list
// grows. The formula counter is changed inside equations, beside parts of them
// that have nothing to do with it, by 1 and by 10. A state can hold a function.
// A subslide has to start from the function the slide started with, never from
// the result of calling it, so the function items are read through `view`, which
// calls the function.
#let custom-items = (
  doubling: (item: doubling, start: 0, change: n => n * 2 + 1),
  capped: (item: capped, start: 0, change: n => calc.min(2 * n + 1, 20)),
  formula: (item: formula, start: 0, change: n => n + 11),
  log: (item: log, start: "", change: text => text + "x"),
  entries: (item: entries, start: [], change: content => content + [x]),
  book: (
    item: book,
    start: (n: 0),
    change: book => (n: book.n + 1, ..(("k" + str(book.n)): true)),
  ),
  seen: (item: seen, start: (), change: list => list + (list.len(),)),
  hook: (
    item: hook,
    start: x => x,
    change: f => x => f(x) + 1,
    view: f => f(0),
  ),
  table-hook: (
    item: table-hook,
    start: (run: x => x, calls: 0),
    change: t => (run: x => (t.run)(x) + 10, calls: t.calls + 1),
    view: t => ((t.run)(0), t.calls),
  ),
  swap: (
    item: swap,
    start: x => x,
    change: _ => x => x * 100,
    view: f => f(7),
  ),
)
#let view-item(spec, value) = if "view" in spec { (spec.view)(value) } else {
  value
}

#let read-item(item) = if type(item) == counter {
  item.get().first()
} else { item.get() }

// What a slide shows. The records come before every change of the body, so on
// every subslide they hold the value the slide began with, plus what its heading
// and its preamble count. A footnote behind a pause is not made while it
// is covered, only the step of the counter and a marker of the same width are,
// and a citation that a footnote stands in for is covered the same way by a
// show rule at layout time, so its step is not in the slide's content.
#let deck-body(slide, record: true, cite: false, pauses: 1) = {
  if record {
    context {
      for (name, spec) in custom-items {
        build-record(slide, view-item(spec, read-item(spec.item)), group: name)
      }
      build-record(
        slide,
        counter(math.equation).get().first(),
        group: "equation",
      )
      build-record(
        slide,
        counter(figure.where(kind: image)).get().first(),
        group: "image",
      )
      build-record(
        slide,
        counter(figure.where(kind: table)).get().first(),
        group: "table",
      )
      build-record(slide, counter(footnote).get().first(), group: "footnote")
      build-record(slide, unseen.get().first(), group: "unseen")
      build-record(slide, listed.get().first(), group: "listed")
      build-record(
        slide,
        counter(heading).get().at(1, default: 0),
        group: "heading",
      )
    }
  }
  for (name, spec) in custom-items {
    if name != "formula" { spec.item.update(spec.change) }
  }
  $ x^(#formula.update(n => n + 1) 2) $
  $ (#formula.update(n => n + 10) a) / #footnote[In math] $
  figure(kind: image, supplement: [Figure], rect(width: 3mm, height: 3mm))
  figure(kind: table, supplement: [Table], rect(width: 3mm, height: 3mm))
  if cite { uncover(1)[See @knuth] }
  if pauses > 0 { pause }
  [Covered#footnote[Behind a pause]]
  $ y $
  // The panel is off, so a note changes nothing, and nothing says it may not.
  speaker-note[#doubling.update(n => n * 2) #log.update(text => text + "x")]
  for part in range(1, pauses) {
    pause
    [Part #part#footnote[Part #part]]
  }
}

// How often each part of the deck changes the custom counters and the custom
// states, which is once per page where a slide does not freeze them, what it
// counts of the default items, as the document numbers them, and whether its
// preamble has the equation and the table figure. The records of a slide are
// compared with the value after the parts before it.
#let deck-columns = (
  "counters",
  "states",
  "equation",
  "image",
  "table",
  "footnote",
  "heading",
  "preamble",
)
#let deck = (
  // A static slide comes first, which the dry run must neither rewind nor
  // replay. Equations and headings are not numbered yet.
  (1, 1, 0, 1, 1, 2, 0, 0),
  // `setting` numbers the equations of this slide only. The citation steps the
  // footnote counter.
  (1, 1, 3, 1, 1, 3, 0, 0),
  // Four subslides, each of which has to start from the value the slide began
  // with, however many are in front of it, with a footnote on each of the later
  // ones, covered on the subslides before.
  (1, 1, 0, 1, 1, 5, 0, 0),
  // A static slide between animated ones, and its page recalled.
  (1, 1, 0, 1, 1, 2, 0, 0),
  (1, 1, 0, 1, 1, 2, 0, 0),
  // From here on a set rule numbers the equations. This slide freezes none of
  // the custom counters, so they change on both subslides.
  (2, 1, 3, 1, 1, 2, 0, 0),
  // A slide that freezes nothing changes every item on both subslides, the
  // covered parts and its heading too. A set rule numbers the headings from here
  // on.
  (2, 2, 6, 2, 2, 4, 2, 0),
  // A slide whose preamble has a numbered equation and a figure of a table.
  (1, 1, 4, 1, 2, 2, 1, 1),
  // The last subslide of that slide, recalled, without its preamble.
  (1, 1, 3, 1, 1, 2, 1, 0),
  // Equations are not numbered from here on, and a show-set rule takes the
  // numbering off the headings of this slide.
  (1, 1, 0, 1, 1, 3, 0, 0),
  // The last slide numbers its equations with `setting`.
  (1, 1, 3, 1, 1, 2, 1, 0),
).map(row => deck-columns.zip(row).to-dict())
// The subslides of the slides with records: 0, 1, 2, 9 and 10.
#let recorded = (1, 2, 4, 2, 2)

#let get-custom-before(name, slide) = {
  let spec = custom-items.at(name)
  let times = if type(spec.start) == int { "counters" } else { "states" }
  let value = spec.start
  for part in deck.slice(0, slide) {
    for _ in range(part.at(times)) { value = (spec.change)(value) }
  }
  value
}
#let get-custom-viewed(name, slide) = view-item(
  custom-items.at(name),
  get-custom-before(name, slide),
)
// The heading of a slide and its preamble come before its records.
#let count-at-record(name, slide) = {
  let part = deck.at(slide)
  let ahead = if name == "heading" { part.heading } else if (
    name in ("equation", "table")
  ) { part.preamble } else { 0 }
  deck.slice(0, slide).map(part => part.at(name)).sum(default: 0) + ahead
}

#let numbered-equations(body) = {
  set math.equation(numbering: "(1)")
  body
}

// The preamble of a slide is part of the slide, so the dry run repeats what it
// does to a frozen item, the step of a counter, and the numbered equation and
// the figure that it counts, as the slide's own numbering says. A figure without
// a kind takes it from the table in its body. What the preamble leaves in the
// document, a counter that is not frozen and a marker that something queries,
// must not be repeated.
#let preamble-config = config-common(
  slide-preamble: self => [#steps.step()#frozen-steps.step()#metadata(
      "pre",
    )<preamble-marker>$ p $#figure(table[t])],
)

// The dry run starts at the first animated slide, as nothing before it is
// rewound. So a change there that the dry run cannot see, as in a `context`, is
// allowed, and the slides behind it start from it.
#slide[
  == Static
  #deck-body(0, pauses: 0)
  #context unseen.step()
  #bibliography(bib-knuth, title: none)
]

// The list items change a counter around a pause. The changes that stand between
// the items of a list are moved behind it by Typst, so the slide ends with the
// value of the change in the middle.
#slide(setting: numbered-equations)[
  == Numbered by setting
  #deck-body(1, cite: true, pauses: 0)
  - #listed.update(1)
  #listed.update(7)
  #pause
  - #listed.step()
  - #listed.update(4)
]

#slide[
  == Four subslides
  #deck-body(2, cite: true, pauses: 3)
]

#slide[
  == Static recalled
  #deck-body(3, record: false, pauses: 0)
] <static-recalled>

// A recalled page changes the items again, so it is in the dry run, and the
// slides behind it start from there. It marks the start of its slide once.
#touying-recall(<static-recalled>, subslides: 1)

#set math.equation(numbering: "(1)")

// A slide can freeze less than the others, or nothing. Its subslides change the
// items it does not freeze once per subslide, and the dry run has to count them
// the same way, or the next animated slide starts too low.
#slide(config: config-common(frozen-counters: ()))[
  == Freezing less
  #deck-body(5, record: false)
]

#set heading(numbering: "1.1")

#slide(config: config-common(enable-frozen-states-and-counters: false))[
  == Freezing nothing
  #deck-body(6, record: false)
]

#slide(config: preamble-config)[
  == Preamble
  #deck-body(7, record: false)
] <animated-recalled>

// The recalled last subslide has no preamble, so the dry run must not repeat it.
#touying-recall(<animated-recalled>, subslides: 2)

#set math.equation(numbering: none)

// A show-set rule switches the numbering of the headings of one level off, where
// the dry run does not look: it counts the headings as the document resolved
// them.
#let unnumbered-headings(body) = {
  show heading.where(level: 2): set heading(numbering: none)
  body
}

#slide(setting: unnumbered-headings)[
  == Show-set
  #deck-body(9, cite: true)
]

// The last slide has no slide behind it that reads its values, so only its own
// records show that the dry run reaches it. The dry run is laid out at its end,
// with its own idea of what the items hold, and what the document ends with must
// stay the real value, for everything that asks for the final value of a
// counter or a state, like a total in a footer.
#slide(setting: numbered-equations)[
  == Last
  #deck-body(10)
  #context {
    let names = custom-items.keys()
    let expected = (
      ..names
        .map(name => (name, get-custom-viewed(name, deck.len())))
        .to-dict(),
      equation: deck.map(part => part.equation).sum(),
      preamble-steps: 1,
      frozen-steps: 1,
    )
    let ends-with = (
      ..names
        .map(name => (
          name,
          view-item(custom-items.at(name), read-item(
            custom-items.at(name).item,
          )),
        ))
        .to-dict(),
      equation: counter(math.equation).get().first(),
      preamble-steps: steps.get().first(),
      frozen-steps: frozen-steps.get().first(),
    )
    let final-values = (
      ..names
        .map(name => {
          let item = custom-items.at(name).item
          let value = item.final()
          (
            name,
            view-item(
              custom-items.at(name),
              if type(item) == counter { value.first() } else { value },
            ),
          )
        })
        .to-dict(),
      equation: counter(math.equation).final().first(),
      preamble-steps: steps.final().first(),
      frozen-steps: frozen-steps.final().first(),
    )
    assert.eq(
      ends-with,
      expected,
      message: "the last slide must end with the real values",
    )
    assert.eq(
      final-values,
      expected,
      message: "the final values must be the real ones",
    )
    assert.eq(
      query(<preamble-marker>).len(),
      1,
      message: "the dry run must not repeat what the preamble leaves in the document",
    )
  }
  #for name in custom-items.keys() {
    check-records(
      slide => get-custom-viewed(name, slide),
      recorded,
      group: name,
    )
  }
  #check-records(slide => int(slide > 0), recorded, group: "unseen")
  #check-records(
    slide => if slide >= 2 { 7 } else { 0 },
    recorded,
    group: "listed",
  )
  #for name in ("equation", "image", "table", "footnote", "heading") {
    check-records(
      slide => count-at-record(name, slide),
      recorded,
      group: name,
    )
  }
]

