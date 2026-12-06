// A heading steps the level of the heading counter that it has, not the first.
// When a `context` also changes the counter, nothing says where among the
// headings the change stands, so the dry run keeps the changes that the slide
// shows and takes one step for every heading of the document behind them, on the
// level of each. A no-op change in a `context` is enough to make a slide one
// whose changes the code does not show in full.
//
// Every slide has a heading of level 3 or 4 in its body, in front of a pause, and
// such a `context`. A slide without a heading of its own does not step the first
// two levels, so the counter keeps them from the section and the slide title
// above, and the slides behind it start from the levels that the headings of the
// slides before it left: a heading of level 3 starts level 4 again, and one of
// level 4 does not touch level 3. Every slide writes down the counter where it
// starts. The test runs under promoted warnings, as touying warns when a slide
// ends with another value than its dry run has.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#show: simple-theme.with(aspect-ratio: "16-9")
#set heading(numbering: "1.1")
#set text(size: 8pt)

#let records(slide) = context build-record(slide, counter(heading).get())

// The levels of the headings, one for every slide.
#let levels = (3, 4, 4, 3, 4, 3, 3)

= Section

== Title

#for (index, level) in levels.enumerate() {
  slide[
    #records(index)
    #context counter(heading).update((..levels) => levels.pos())
    #heading(level: level)[Heading #index]
    A #pause B
  ]
}

#slide[
  #records(levels.len())
  Last
]

// What a counter of headings holds after the headings before the slide, which
// is what plain Typst gives for the same code.
#let get-levels(slide) = {
  let value = (1, 1)
  for level in levels.slice(0, slide) {
    value = value.slice(0, calc.min(value.len(), level))
    while value.len() < level { value.push(0) }
    value.at(level - 1) += 1
  }
  value
}
#check-records(get-levels, (2,) * levels.len() + (1,))
