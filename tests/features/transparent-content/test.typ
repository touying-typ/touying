// Content that draws nothing stands in front of a slide without making a slide
// of its own: counter and state updates, `#metadata`, spaces, comments and the
// results of `#let` and `#import`. Theorion's `#set-inherited-levels(1)` in the
// preamble of a deck is such an update. The content runs at the start of the
// next slide, in order with that slide's own updates, whether it stands in
// front of the first heading, in front of the first or of a later `#slide`, in
// front of a styled node that holds slides, or behind the last slide.
//
// This is intentionally a compile-only tytanic test without `ref/*.png`: the
// assertions inside the document are the test. An empty slide shows up as a
// page that is too many. An explicit `#slide[]` is a slide, though, even if it
// is empty, and a recall of a slide does not run its preamble a second time.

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
    assert.eq(utils.slide-counter.get().first(), 11)
    // Three slides of headings, two plain ones, the labelled ones, the empty
    // slide, the two recalls (the second one repeats a subslide of its slide),
    // and the two inside the styled node: no slide for the updates.
    assert.eq(utils.last-slide-counter.final().first(), 11)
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
