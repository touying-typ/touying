// The footer and the preambles of a slide are laid out on every subslide, and
// what they step has to count once, like the content does. One deck carries: a
// footnote in the preamble of a slide, which the later subslides start behind, a
// footer with an equation and a footnote, and a page preamble that steps a
// counter and a state. The header has its own tests.
//
// The last slide reads every item where the body starts, which is only the
// expected value when each earlier slide counted its parts once. The deck is
// checked under promoted warnings, as touying warns when a slide ends with
// another value than its dry run has.

#import "/lib.typ": *
#import themes.simple: *

#let pages = counter("pages")
#let seen = state("seen", 0)

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  footer: [Footer#footnote[in the footer] $ f $],
  config-common(
    reset-footnote-number-per-slide: false,
    frozen-counters: (pages,),
    frozen-states: (seen,),
    page-preamble: {
      pages.step()
      seen.update(n => calc.min(n + 1, 2))
    },
  ),
)

#slide(config: config-common(
  slide-preamble: self => if self.subslide == 1 [Pre#footnote[in the preamble]],
))[
  A#footnote[first] #pause B#footnote[second] #pause C
]

#slide[
  D #pause E
]

#slide[
  #context {
    // The first slide counts its preamble, two footnotes and its footer, the second
    // its footer, and every slide one equation and one page.
    assert.eq(counter(footnote).get(), (5,))
    assert.eq(counter(math.equation).get(), (2,))
    assert.eq(pages.get(), (3,))
    assert.eq(seen.get(), 2)
  }
  #pause
  Last
]
