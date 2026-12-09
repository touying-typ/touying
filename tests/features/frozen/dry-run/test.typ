// The dry run is a hidden second copy of the slides that lies at the end of the
// document. Touying feeds it the changes that a slide announces with
// `touying-notify-contextual-update`, and nothing that looks at the document may
// find it: queries, the bibliography, citations, references, footnotes, outlines
// of equations and figures. Each would show up twice, or break.
//
// The scenarios share one deck of four animated slides. Each carries every
// announced item at once, each with its own counter or state and record group,
// and some also carry trace elements. A static slide with the bibliography and
// the outlines, and a slide that does not freeze, sit in front of the last
// animated slide, so the dry run covers both. The last slide records what it
// starts with, which is only right when the dry run reaches it.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#let closure-c = counter("closure-c")
#let closure-log = state("closure-log", "")
#let closure-fixed = counter("closure-fixed")
#let here-c = counter("here-c")
#let package-c = counter("package-c")
#let pair-c = counter("pair-c")
#let off-c = counter("off-c")
#let package-log = state("package-log", "")
#let change(n) = n * 2 + 1

#let bib-data = bytes(
  "@book{a, author={Alpha}, title={Book A}, publisher={P}, year={2020}}\n"
    + "@book{b, author={Bravo}, title={Book B}, publisher={Q}, year={2021}}",
)

// What a package does: it changes a counter and a state inside its own context.
#let package-box(body) = context {
  package-c.update(change)
  package-log.update(text => text + "x")
  block(body)
}

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    frozen-counters: (
      closure-c,
      closure-fixed,
      here-c,
      package-c,
      pair-c,
      off-c,
    ),
    frozen-states: (closure-log, package-log),
  ),
)

// Equal closures: a helper that is called twice on a slide announces the same
// closure twice. Each announcement has its own place, so each counts the entries
// before itself, and a slide ends with four more than it started with.
#let pair-entry() = {
  [#metadata("pair") <pair-entry>]
  touying-notify-contextual-update(() => {
    pair-c.update(query(selector(<pair-entry>).before(touying-here())).len())
  })
}

// Freezing off: a slide that does not freeze changes the counter on every
// subslide, and its announcements are replayed at their own places too. It has
// two subslides and shows the entry on each.
#let off-entry() = {
  [#metadata("off") <off-entry>]
  touying-notify-contextual-update(() => {
    off-c.update(query(selector(<off-entry>).before(touying-here())).len())
  })
}

// Trace elements on the animated slides, before and after the pause. A
// reference to a labelled equation would be an error if the dry run had a
// second copy of it. Equations and figures would be listed in the outlines.
#let trace-before = (
  [Shows @b #metadata("marker") <marker-animated>],
  [See @equation-static and @equation-animated.],
  [$ a = 1 $ #figure(rect(width: 1cm), caption: [Caption])],
)
#let trace-after = (
  [Then $ y = 2 $ <equation-animated> and a note#footnote[Second note].],
  none,
  [$ b = 2 $],
)

// Every slide writes down what it starts with, before its own changes, on both
// subslides, then announces its changes:
// - closure: the dry run calls the closure again, in a `context` of its own, so
//   a change that doubles, a string that grows and a set to a number are
//   replayed as the closure gives them.
// - here: `touying-here` is the place of the announcement in the slide and in
//   the dry run at the end of the document, so a query of the headings before it
//   finds the same.
// - package: the change sits in a `context` of a package and cannot be moved
//   into a closure. The slide shows and runs the content, the dry run runs the
//   mirror, and the step made in plain view is not replayed twice.
#let dense-slide(number) = {
  [== Dense #number]
  context {
    build-record(
      number,
      (
        c: closure-c.get().first(),
        log: closure-log.get(),
        fixed: closure-fixed.get().first(),
      ),
      group: "closure",
    )
    build-record(number, here-c.get().first(), group: "here")
    build-record(number, pair-c.get().first(), group: "equal-closures")
    build-record(number, off-c.get().first(), group: "freezing-off")
    build-record(
      number,
      (c: package-c.get().first(), log: package-log.get()),
      group: "package",
    )
  }
  touying-notify-contextual-update(() => {
    closure-c.update(change)
    closure-log.update(text => text + "x")
    closure-fixed.update(100 + number)
  })
  touying-notify-contextual-update(() => {
    here-c.update(query(selector(heading).before(touying-here())).len() * 10)
  })
  pair-entry()
  pair-entry()
  touying-notify-contextual-update(
    package-box[A box of the package],
    mirror: () => {
      package-c.update(change)
      package-log.update(text => text + "x")
    },
  )
  trace-before.at(number, default: none)
  pause
  trace-after.at(number, default: none)
}

#for number in range(3) { dense-slide(number) }

// Trace: the bibliography, a citation, a labelled equation and a footnote on a
// slide without subslides, and the outlines, which would list an equation or a
// figure of the dry run. The unnumbered headings of the outline titles must not
// step the heading counter in the dry run.
== References

#set text(size: 12pt)
#show outline: set heading(level: 3)
#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 1em,
  [Cites @a, an equation $ x = 1 $ <equation-static> and a note#footnote[First note].
    #bibliography(bib-data, style: "ieee", title: none)],
  outline(target: math.equation),
  outline(target: figure.where(kind: image)),
)

#slide(config: config-common(enable-frozen-states-and-counters: false))[
  #off-entry()
  #pause
  Two
]

// An entry without an announcement after the slide that does not freeze: a
// closure that counted at the end of the document, not at its own place, would
// count it too.
#dense-slide(3)
#metadata("off") <off-entry>

#check-records(
  slide => (
    c: if slide == 0 { 0 } else { get-value-after(change, 0, slide - 1) },
    log: "x" * slide,
    fixed: if slide == 0 { 0 } else { 100 + slide - 1 },
  ),
  (2,) * 4,
  group: "closure",
)

// The closure of a slide sees the heading of that slide too, as it comes before,
// so the next slide starts with ten per dense slide before it. The headings of
// the static slide come after the closure of "Dense 2".
#check-records(slide => slide * 10, (2,) * 4, group: "here")

#check-records(slide => 4 * slide, (2,) * 4, group: "equal-closures")

// Only the last slide comes after the slide that does not freeze, which counts the
// entry on both subslides.
#check-records(
  slide => if slide == 3 { 2 } else { 0 },
  (2,) * 4,
  group: "freezing-off",
)

#check-records(
  slide => (
    c: if slide == 0 { 0 } else { get-value-after(change, 0, slide - 1) },
    log: "x" * slide,
  ),
  (2,) * 4,
  group: "package",
)

#context {
  // References to labels that occur once compile. A second copy of any of the
  // labelled equations would have been an error above.
  assert.eq(
    query(bibliography).len(),
    1,
    message: "the dry run must not add a bibliography instance",
  )
  // The marker is on both subslides of its slide, and nowhere else.
  assert.eq(
    query(<marker-animated>).len(),
    2,
    message: "the dry run must not repeat labelled content",
  )
  // A numbered style numbers by the first citation of a key, so a citation in
  // front of the slides would renumber them. One on the static slide, one on
  // each subslide of "Dense 0".
  assert.eq(query(cite).len(), 3, message: "the dry run must not cite anything")
  // The citations, and the two references to equations on each subslide of
  // "Dense 1".
  assert.eq(
    query(ref).len(),
    7,
    message: "the dry run must not refer to anything",
  )
  // One on the static slide, one on each subslide of "Dense 0", covered on the
  // first, and two on each subslide of "Dense 2".
  assert.eq(
    query(math.equation).len(),
    1 + 2 + 4,
    message: "the dry run must not contain equations",
  )
  // One on the static slide, and one on the second subslide of "Dense 0".
  // Covered, a footnote is not created at all.
  assert.eq(
    query(footnote).len(),
    2,
    message: "the dry run must not add footnotes, whose entries are laid out on a page",
  )
  // One figure on each subslide of "Dense 2".
  assert.eq(
    query(figure.where(kind: image)).len(),
    2,
    message: "the dry run must not contain figures",
  )
  assert.eq(
    counter(figure).final(),
    (query(figure).len(),),
    message: "the dry run must not count figures",
  )
  // The dry run is laid out once, and starts at the marker that `touying-select-real`
  // selects up to. It holds no copy of a heading when no frozen counter takes its
  // levels from the headings, so both queries find the same.
  assert.eq(
    query(<touying-dry-run-start>).len(),
    1,
    message: "an animated deck has exactly one dry run",
  )
  assert.eq(
    query(touying-select-real(heading)).len(),
    query(heading).len(),
    message: "the dry run must not hold copies of the headings",
  )
}
