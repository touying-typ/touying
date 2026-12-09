// `outline-only-on-last-subslide` keeps the copies of an animated slide's
// elements out of an outline.
//
// A slide is laid out once per subslide, so `outline(target: figure)` lists a
// figure once per subslide. With the option, an outline takes its elements from
// the last subslide and from whatever is not a copy. This is on by default, and
// one slide below turns it off.
//
// What is counted is the elements that each outline selects, recorded by a
// `show outline` rule outside of the slides.
//
// Compile-only: the elements are read back from the document.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import cosmos.clouds: *

#show: show-theorion
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    new-section-slide-fn: none,
    frozen-counters: (theorem-counter,),
  ),
)
#set math.equation(numbering: "(1)")

// The elements the outlines list. A rule outside of the slides sees an outline
// after the option has changed its target, and what the target selects, less
// what the outline leaves out for being unoutlined, is what it lists. Theorion
// makes its own entries, so the entries themselves cannot be observed.
#show outline: it => {
  [#metadata(it.target)<outline-target>]
  it
}
#let listed() = (
  query(<outline-target>)
    .map(it => query(it.value))
    .flatten()
    .filter(it => it.at("outlined", default: true))
)
// The caption of a copy that the slide covers is stored hidden, so that a recall of
// it can cover it again, and its text is inside the `hide`.
#let text-of(it) = if type(it) == str {
  it
} else if it.has("text") {
  it.text
} else if it.has("body") {
  text-of(it.body)
} else if it.has("children") {
  it.children.map(text-of).join()
} else { "" }
#let caption-text(it) = text-of(it.caption.body)
#let name-of(it) = if it.func() == figure {
  caption-text(it)
} else if it.func() == heading {
  it.body.text
}
#let entries(name) = listed().filter(it => name-of(it) == name).len()
#let copies(name) = (
  query(figure)
    .filter(it => it.caption != none and caption-text(it) == name)
    .len()
)
// A figure called `name` is made `copies-made` times and has one entry.
#let has-one-entry(name, copies-made) = {
  assert.eq(copies(name), copies-made, message: name + " copies")
  assert.eq(entries(name), 1, message: name + " entries")
}

== Figures and a label <plain>

#figure(rect(width: 2cm, height: 1cm), caption: [BoxA]) <box-a>

#pause

#figure(rect(width: 2cm, height: 1cm), caption: [BoxB])

Both figures are shown, and @box-a still resolves.

== A theorem and a table

#theorem(title: "Euclid")[There are infinitely many primes.]

#pause

#figure(table(columns: 1)[cell], caption: [Tab])

// What a deferred config collects in front of the slide is hoisted into it,
// which makes its recall a rendering of the slide of its own.
#show: touying-set-config.with(config-common(), defer: true)
#counter(figure).update(0)

== Explicit arguments <explicit>

#figure(rect(width: 2cm, height: 1cm), caption: [Never], outlined: false)

#pause

#figure(rect(width: 2cm, height: 1cm), caption: [Always], outlined: true)

== A figure with its own steps, and one that a context makes

#context figure(rect(width: 2cm, height: 1cm), caption: [Ctx])

#figure(
  [#rect(width: 2cm, height: 1cm) #pause #rect(
      width: 2cm,
      height: 1cm,
      fill: gray,
    )],
  caption: [Steps],
) <steps>

// Out of the way, but outlined: enough entries for the columns below.
#place(hide(for i in range(1, 13) {
  figure([], kind: "col", supplement: [Col], caption: "Item " + str(i))
}))

== Without the option

#slide(config: config-common(outline-only-on-last-subslide: false))[
  #figure(rect(width: 2cm, height: 1cm), caption: [Off])

  #pause

  Every copy of the figure is outlined.
]

== A heading and an equation

=== Inner

#figure(rect(width: 2cm, height: 1cm), caption: [WithHeading])

$ a^2 + b^2 = c^2 $ <pythagoras>

#pause

$ e^(i pi) + 1 = 0 $

See @pythagoras.

== Recalled pages

The first page of an earlier slide, which does not make its figures count again:

#touying-recall(<plain>, subslides: 1)

And a figure with its own steps, which is a copy as well:

#touying-recall(<steps>)

== Recalled slide

#touying-recall(<explicit>)

== Columns and the rules of a user

// The way to put an outline into columns. The re-made outline sits inside the
// layout, so its measure must still settle.
#set text(size: 0.7em)
#block(height: 3cm, components.adaptive-columns(
  outline(target: figure.where(kind: "col"), title: none),
))

// Rules of a user inside the slide, which pass the outline on, or only change
// how its entries look.
#[
  #show outline: it => {
    set text(size: 0.9em)
    it
  }
  #show outline.entry: it => it
  #outline(target: figure.where(kind: "col"), title: none)
]

= Checks

== The outlines

#set text(size: 0.5em)

#outline(target: figure, title: [Figures]) <figures>

#outline(target: math.equation, title: none)

#outline(target: heading.where(level: 3), title: none)

#context {
  // The copy count is the pages of the slide plus those of the recalls that
  // show it.
  has-one-entry("BoxA", 3)
  has-one-entry("BoxB", 3)
  has-one-entry("Euclid", 2)
  has-one-entry("Tab", 2)
  // `Always` is made once more by the recalled slide.
  has-one-entry("Always", 4)
  has-one-entry("Steps", 3)
  has-one-entry("Ctx", 2)
  has-one-entry("WithHeading", 2)
  assert.eq(entries("Never"), 0)
  assert.eq(copies("Never"), 4)
  // The slide with the option turned off keeps its copies.
  assert.eq(copies("Off"), 2)
  assert.eq(entries("Off"), 2)

  // An item is in the outline of every figure, in the columns, and in the one
  // with the user's rules.
  assert.eq(copies("Item 1"), 2)
  assert.eq(entries("Item 1"), 3)

  // An equation has no `outlined` field, and is limited like the rest.
  assert.eq(listed().filter(it => it.func() == math.equation).len(), 2)
  assert.eq(query(math.equation).len(), 4)
  // A heading in the body is listed once, and so is every slide title.
  assert.eq(entries("Inner"), 1)
  // The outline kept its label and its title.
  assert.eq(query(<figures>).len(), 1)
}
