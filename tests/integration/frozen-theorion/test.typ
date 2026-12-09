// Theorion's counters are not plain Typst counters, so the dry run behind the
// frozen counters and states has to work out what its environments do to them.
// A theorem, lemma or corollary steps a labelled metadata element, a proof takes
// the step of its last equation back in a `context`, and how many levels of the
// headings a counter shows lives in a state of its own. The dry run must also stay
// out of the document: the headings it copies must not be found.
//
// The test has two parts. The deck comes first, without levels: every slide has
// the same environments and two of the shapes of proofs below, side by side, and
// the equation, theorem and figure counters carry over every slide of the
// document, so that it only settles if the dry run takes a constant number of
// layout passes. The levels come last, as the dry run is laid out at the end of
// the document and has to cope with levels that change on the way there. The last
// slide of the document is animated and records a counter, so that the test only
// passes when the dry run reaches it.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import "../../features/frozen/common.typ": *
#import cosmos.clouds: *
#show: show-theorion
#set-inherited-levels(0)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    new-section-slide-fn: none,
    frozen-counters: (theorem-counter, counter(figure.where(kind: "theorem"))),
    // The levels change between the slides of the second part, at the end of the
    // slide above.
    frozen-states: (state("richer-inherited-levels:theorem", 2),),
  ),
)

// Small enough that the busiest slide fits on one page.
#set text(size: 6pt)

#let numbered(body) = math.equation(block: true, numbering: "(1)", body)

#let read-counters() = (
  counter(math.equation).get().first(),
  (theorem-counter.get)().first(),
  counter(figure.where(kind: "theorem")).get().first(),
)

// What the shapes of proofs do to the equation counter, and how many theorems
// they add, each one a figure of kind theorem as well. Each shape keeps a rule of
// its own.
#let shapes = (
  // A proof, a solution or a conclusion with a QED symbol numbers its last display
  // equation with it and takes the step of the equation counter back, in a
  // `context`, also when the equation ends a list item. A proof whose QED symbol
  // is off, or that is hidden, does not touch the counter, and a proof under a
  // numbering of equations counts its equation.
  qed: (
    body: {
      proof[It follows from $ a^2 + b^2 = c^2 $]
      proof[
        - First
        - Last, with $ a + b = c $
      ]
      solution(qed: sym.square)[The result is $ a = b $]
      proof(qed: none)[Plain $ a = b $]
      {
        set-result("noanswer")
        proof[Hidden $ a = b $]
        set-result("answer")
      }
      {
        set math.equation(numbering: "(1)")
        proof[It follows from $ a = b $]
        [$ a = c $]
      }
    },
    equations: n => n + 2,
    theorems: 0,
  ),
  // A proof in a proof, a proof whose symbol was placed by hand with `qedhere`,
  // and a proof in the body of a theorem: none of them counts. The same proofs
  // stand on the slide of the second part that freezes nothing.
  nested: (
    body: {
      numbered[y = x]
      proof[Outer #proof[Inner $ a = b $] $ b = c $]
      proof[Placed by hand #qedhere $ c = d $]
      theorem[Claim #proof[Inner $ d = e $]]
      counter(math.equation).update(n => n * 3)
    },
    equations: n => (n + 1) * 3,
    theorems: 1,
  ),
  // A change of the equation counter right in front of a proof is the slide's
  // own, even though an update of Theorion's QED stack follows it, as the step
  // that the proof takes back does. That one stands before the pop of the stack
  // at the end of the proof, the slide's change before the push at its start.
  before: (
    body: {
      numbered[y = x]
      counter(math.equation).update(n => n * 3)
      proof[First $ a = b $]
      counter(math.equation).update(n => n * 3)
      proof[Second $ b = c $]
    },
    equations: n => (n + 1) * 9,
    theorems: 0,
  ),
  // An equation with a numbering of its own keeps it: numbered, it shows its
  // number and the step is taken back all the same; unnumbered, it does not step
  // the counter, and taking the step back lowers it by one.
  own: (
    body: {
      numbered[y = x]
      numbered[y = z]
      counter(math.equation).update(n => n * 3)
      proof[Numbered #numbered[a = b]]
      proof[Unnumbered #math.equation(block: true, numbering: none)[b = c]]
    },
    equations: n => (n + 2) * 3 - 1,
    theorems: 0,
  ),
  // A change of the equation counter that the slide makes behind the proof works
  // on the count of the equations before the proof.
  after: (
    body: {
      {
        set math.equation(numbering: "(1)")
        [$ y = x $]
      }
      proof[It follows from $ a^2 + b^2 = c^2 $]
      counter(math.equation).update(n => n * 2)
    },
    equations: n => (n + 1) * 2,
    theorems: 0,
  ),
)

// Every shape stands on a slide that another slide or the second part reads, and
// the proofs stand on two of them.
#let deck = (
  ("qed", "nested"),
  ("before", "own"),
  ("after", "qed"),
)

/// The counters after the first `slides` slides of the deck. Every slide adds
/// two theorems and two figures of kind theorem besides those of its shapes.
#let get-deck-value(slides) = {
  let (equations, theorems, figures) = (0, 0, 0)
  for names in deck.slice(0, slides) {
    for name in names {
      let shape = shapes.at(name)
      equations = (shape.equations)(equations)
      theorems += shape.theorems
      figures += shape.theorems
    }
    theorems += 2
    figures += 2
  }
  (equations, theorems, figures)
}


// The first part: no levels, so the dry run needs no copy of the headings, and
// the document has no headings but its own.
#for (slide, names) in deck.enumerate() {
  // The first slide has a label to be recalled below.
  if slide == 0 [== Deck #slide <first-deck>] else [== Deck #slide]
  context build-record(slide, read-counters(), group: "start")
  // A theorem and the lemma made inside its body share a counter, which is
  // only laid out in a `context` that the dry run drops, so its steps are found
  // in the metadata Theorion leaves for restating. An environment steps the
  // counter of its figure kind, whatever its own counter does: a box does not,
  // and neither does one with a number given. The corollary counter is not
  // frozen: it inherits from the theorem counter, so it always takes levels,
  // which would make the dry run keep the headings of this part.
  // The theorem of the first slide has a label, to be recalled below.
  let nested = theorem[Theorem #slide #lemma[Nested lemma]]
  if slide == 0 [#nested<recalled-theorem>] else { nested }
  theorem-box[Not counted]
  theorem(number: 7)[Counted as a figure only]
  corollary[Corollary #slide]
  for name in names { shapes.at(name).body }
  context build-record(slide, read-counters(), group: "end")
  [Subslide one]
  pause
  [Subslide two]
  // Stands at the end of the last slide of the part, so the next part starts
  // from the levels the counter was made with.
  if slide == deck.len() - 1 {
    set-inherited-levels(2)
    (theorem-counter.update)((0,))
  }
}

// A recalled theorem is a copy that Typst makes in a `context`, where the dry run
// cannot look. It goes back in time: it shows the number that the theorem has,
// and the counter has the value in front of the recall behind it, so the check
// that a slide ends with the value of its dry run, which this test runs under
// promoted warnings, holds.
#touying-recall(<recalled-theorem>)<recalled-copy>

// A recalled slide goes back in time too: it holds the numbers of the first slide
// on both of its subslides, and the slides after it do not know about it.
#touying-recall(<first-deck>)

#context {
  let at(name) = (theorem-counter.at)(query(name).first().location())
  assert.eq(at(<recalled-copy>), at(<recalled-theorem>))
  assert.eq(at(<recalled-copy>), (0,))
}

#check-records(get-deck-value, (2,) * (deck.len() + 1), group: "start")
#check-records(
  slide => get-deck-value(slide + 1),
  (2,) * (deck.len() + 1),
  group: "end",
)

// The headings of the deck are told apart by their text, as the dry run of the
// part below keeps copies of the headings it has. The recalled slide has the
// hidden heading of its slide again.
#context assert.eq(
  query(heading).filter(it => repr(it.body).contains("Deck")).len(),
  deck.len() + 1,
  message: "the dry run has put headings into the document",
)

#set heading(numbering: "1.1")


// The second part: with levels, a theorem is numbered with the numbers of the
// headings above it. The dry run has to hold the headings, or a theorem is
// numbered as if it came after the last heading of the document. Theorion keeps
// how many levels a counter shows in a state which the counter does not freeze.
// A `set-inherited-levels` between two slides stands at the end of the slide
// above, and the later subslides of that slide would start under the new value
// if the state were not frozen as well. The equation counter still carries the
// deck's count.
#let read-levels-record() = (
  (theorem-counter.get)(),
  counter(math.equation).get().first(),
)

#let build-slide(slide, name) = [
  #theorem[#name]
  #context build-record(slide, read-levels-record(), group: "levels")
  #pause
  #lemma[Another]
]

= Section

== First

// The first theorem after a heading is numbered 1 below that heading on both
// subslides, wherever the dry run is laid out.
#build-slide(0, "One")
// A heading in the body with a footnote in its title. The copy of it that the dry
// run keeps must not make a footnote of its own.
=== Sub heading#footnote[Sub note]
#set-inherited-levels(1)

// A section and a slide that freeze nothing. The dry run keeps their headings all
// the same, or the sections after them are numbered one too low. The dry run
// counts the two numbered equations of the slide, one for each subslide.
= Off section

#slide(config: config-common(enable-frozen-states-and-counters: false))[
  == Off slide

  #numbered[y = x]
  #proof[Outer #proof[Inner $ a = b $] $ b = c $]
  #proof[Placed by hand #qedhere $ c = d $]
  #pause
  Not even this
]

= Next section

== Third

#build-slide(1, "Three")
#set-inherited-levels(0)

== Fourth

#build-slide(2, "Four")
// The last slide of the document is the one that the dry run lies behind, where
// the current heading has to be the real one, not a copy of the dry run.
#context assert(
  utils.current-heading(level: 2).outlined,
  message: "the current heading is a copy of the dry run",
)

// A theorem is numbered with two levels of heading above it, then with one, then
// with none, on every subslide of the slide it is on. In the first slide, the
// subslides after the first one start from the levels of the slide, not from the
// ones its last line sets.
#let deck-equations = get-deck-value(deck.len()).first()
#check-records(
  slide => (
    ((1, 1, 1), (3, 1), (5,)).at(slide),
    deck-equations + if slide >= 1 { 2 } else { 0 },
  ),
  (2, 2, 2),
  group: "levels",
)


#context {
  // The headings of the whole document, not their copies: one for every slide
  // of the deck, and the six of the second part, plus its section and slide that
  // freeze nothing and the heading in the body of its first slide. A body
  // heading is laid out once for every subslide, so those two count twice. The
  // recalled slide has its hidden heading again.
  let headings = query(touying-select-real(heading))
  assert.eq(
    headings.len(),
    deck.len() + 6 + 4 + 1,
    message: "touying-select-real finds more than the headings of the document",
  )
  assert.eq(
    query(touying-select-real(heading.where(level: 2)))
      .map(it => it.body)
      .slice(-2),
    ([Third], [Fourth]),
  )
  // The copies are there, so the plain query has to see more.
  assert(
    query(heading).len() > headings.len(),
    message: "no dry run was laid out, so the test checks nothing",
  )
  // The dry run has no footnote of its own.
  assert.eq(
    query(footnote).len(),
    query(touying-select-real(footnote)).len(),
    message: "the dry run made a footnote",
  )
}
