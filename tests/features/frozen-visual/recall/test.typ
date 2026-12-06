// A slide that is recalled on single pages shows pages of a slide that is
// already in the document, and every page of it changes the items again as any
// page with the code of the slide on it does. The recalled pages continue from
// each other, so the pages that the slide First has, recalled one by one, count
// once each. Every page prints the counters behind its own equation and footnote,
// and Last says the value that plain Typst gives ("want"): the slide First once,
// then the code of First twice more, one equation and one footnote each time.
//
// Page 1, slide First, subslide 1: equation (1), marker 1, "equations 1,
//   footnotes 1".
// Page 2, slide First, subslide 2: the same as page 1, the numbers are not
//   counted again, and "More" behind the printed line.
// Page 3, recalled subslide 1 of First: equation (2), marker 2, "equations 2,
//   footnotes 2".
// Page 4, recalled subslide 2 of First: equation (3), marker 3, "equations 3,
//   footnotes 3", and "More".
// Page 5, slide Last: "equations 3, footnotes 3 (want 3 and 3)", no numbered
//   element of its own, the pages of the slide before did not move it.

#import "/lib.typ": *
#import themes.simple: *

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(reset-footnote-number-per-slide: false),
)
#set text(size: 20pt)

#show footnote.entry: set text(size: 14pt)

// The slide First is shown three times, so it cannot say what it wants.
#let counts(
  want: none,
) = context [
  #if want != none {
    assert.eq(
      (counter(math.equation).get().first(), counter(footnote).get().first()),
      (want, want),
    )
  }
  equations #counter(math.equation).get().first(), footnotes #counter(footnote).get().first()#if want != none [ (want #want and #want)]
]

#slide[
  *First* \
  $ a $
  Word#footnote[a]
  #counts()
  #pause
  More
] <first>

#touying-recall(<first>, subslides: 1)
#touying-recall(<first>, subslides: 2)

#slide[
  *Last* \
  #counts(want: 3)
]
