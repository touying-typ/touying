// With `show-only-notes` the page shows only the notes and the slide as a
// preview, and the header and the footer of the slide are drawn inside the
// preview. They still belong to their slide: the footnote and the equation of the
// footer count once for it, at the end of its last subslide.
//
// The last slide reads both where its body starts. The test runs under promoted
// warnings, as touying warns when a slide ends with another value than its dry
// run has.

#import "/lib.typ": *
#import themes.simple: *

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  footer: [Footer#footnote[in the footer] $ f $],
  config-common(show-only-notes: true, reset-footnote-number-per-slide: false),
)

#slide[
  A #speaker-note[A note] #pause B
]

#slide[
  C #pause D
]

#slide[
  #context {
    assert.eq(counter(footnote).get(), (2,))
    assert.eq(counter(math.equation).get(), (2,))
  }
  #pause
  Last
]
