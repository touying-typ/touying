// Two scenarios about content that a slide takes along or leaves out.
//
// Scenario: content that draws nothing in front of a slide.
//   Counter and state updates, `#metadata`, spaces, comments and the results of
//   `#let` and `#import` stand in front of a slide without making a slide of
//   their own. Theorion's `#set-inherited-levels(1)` in the preamble of a deck is
//   such an update. The content runs at the start of the next slide, in order
//   with that slide's own updates, whether it stands in front of the first
//   heading, in front of the first or of a later `#slide`, in front of a styled
//   node that holds slides, or behind the last slide. An empty slide shows up as
//   a page that is too many. An explicit `#slide[]` is a slide, though, even if
//   it is empty, and a recall of a slide does not run its preamble a second time.
//
// Scenario: a recall of an element whose animation comes from fn-wrappers.
//   A labelled element can get all of its animation extent from fn wrappers and
//   contain no pause at all. Breadcrumb detection must include `last-subslide`,
//   or an explicit recall mistakes it for static content and panics.
//
// This is intentionally a compile-only tytanic test without `ref/*.png`: the
// assertions inside the document are the test. The recall scenario sits between
// two slides of the first one, so that the slides of both are counted below.

#import "/lib.typ": *
#import themes.simple: *

#show: simple-theme.with(aspect-ratio: "16-9")

// Spaces, comments and the results of `#let` and `#import` do not count either.
#import "/lib.typ" as touying
#let unused = 1

#counter("pre").update(5) // a comment

#counter("pre").update(n => n + 1)
#state("pre").update("set")
#state("log").update(("first",))
#[#metadata("before the first slide") <pre-mark>]

= Section

== First

The updates ran before this slide, and in order.
#counter("pre").update(n => n * 2)

#context {
  assert.eq(counter("pre").get().first(), 12)
  assert.eq(state("pre").get(), "set")
  assert.eq(query(<pre-mark>).len(), 1)
  // The section slide comes first, so this is the second slide, not the third.
  assert.eq(utils.slide-counter.get().first(), 2)
}

== Second

#context {
  assert.eq(counter("pre").get().first(), 12)
  assert.eq(utils.slide-counter.get().first(), 3)
}

// Scenario: a recall of an element with an animation extent from fn-wrappers
// (three slides)
== Source

#block[
  #only("1")[first #label("wrapper-recall-first")]
  #only("2")[second #label("wrapper-recall-second")]
] <wrapper-recall-source>

== Recalled second stage

#touying-recall(<wrapper-recall-source>, subslides: 2)

== A nested reducer keeps the rest of its labelled source

#let nested-reducer = touying-reducer(
  reduce: it => it.sum(default: none),
  cover: it => it.map(hide),
  ([inside], pause, [later]),
)
#block[
  before #label("compound-recall-before")
  #nested-reducer
  after #label("compound-recall-after")
] <compound-recall-source>

#only(1)[#touying-recall(<compound-recall-source>, subslides: 1)]

#context {
  // The original two-slide sequence contributes one of each. The recall adds
  // one more occurrence of the selected second stage only.
  assert.eq(query(label("wrapper-recall-first")).len(), 1)
  assert.eq(query(label("wrapper-recall-second")).len(), 2)

  // Two occurrences come from the source's two stages, and the outer `only`
  // limits the recall to one more. The nested reducer may not replace either
  // surrounding sibling.
  assert.eq(query(label("compound-recall-before")).len(), 3)
  assert.eq(query(label("compound-recall-after")).len(), 3)
}

#slide[Plain.]

// Between two slides, in front of a labelled slide.
#state("log").update(log => log + ("between",))
#state("runs-one").update(n => n + 1)
#[#metadata(none) <between-mark>]

#slide[
  #context {
    assert.eq(state("log").get().slice(0, 2), ("first", "between"))
    assert.eq(query(<between-mark>).len(), 1)
  }
  #state("log").update(log => log + ("slide",))
] <one>

#state("runs-two").update(n => n + 1)

#slide[
  #state("log").update(log => log + ("slide",))
] <two>

#slide[]

// A recall renders the slide again, but not the update in front of it.
#touying-recall(<one>)
#touying-recall(<two>, subslides: 1)

#slide[Quote.]

// In front of a styled node that holds slides.
#counter("c").update(5)
#[
  #set text(red)
  #slide[
    #context assert.eq(counter("c").get().first(), 5)
  ]

  == B

  #context {
    assert.eq(counter("c").get().first(), 5)
    assert.eq(utils.slide-counter.get().first(), 13)
    // Three slides of headings, three of the recall scenario, two plain ones,
    // the labelled ones, the empty slide, and the two inside the styled node: no
    // slide for the updates. The two recalls are no slides of their own, they
    // go back to the number of the slide they show and leave the count as it was.
    assert.eq(utils.last-slide-counter.final().first(), 13)
    assert.eq(state("runs-one").final(), 1)
    assert.eq(state("runs-two").final(), 1)
    // The update behind the last slide is part of it.
    assert.eq(state("log").final(), (
      "first",
      "between",
      "slide",
      "slide",
      "slide",
      "slide",
      "last",
    ))
  }
]

#state("log").update(log => log + ("last",))
