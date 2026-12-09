// A slide that is recalled on single pages shows pages of a slide that is
// already in the document. A recalled page goes back in time: it shows the
// numbers that the same page of the slide shows, and the slides behind it go on
// from where the slide before the recall ended. Every page prints the counters
// behind its own equation and footnote, and Last says the value that plain Typst
// gives for the slide First once ("want").
//
// Page 1, slide First, subslide 1: equation (1), marker 1, "equations 1,
//   footnotes 1".
// Page 2, slide First, subslide 2: the same as page 1, the numbers are not
//   counted again, and "More" behind the printed line.
// Page 3, recalled subslide 1 of First: the same as page 1, equation (1),
//   marker 1, "equations 1, footnotes 1".
// Page 4, recalled subslide 2 of First: the same as page 2, with "More".
// Page 5, slide Last: "equations 1, footnotes 1 (want 1 and 1)", no numbered
//   element of its own, the recalled pages did not count.

#import "/lib.typ": *
#import themes.simple: *

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(reset-footnote-number-per-slide: false),
)
#set text(size: 20pt)

#show footnote.entry: set text(size: 14pt)

// Every page that shows the slide First wants the same value, the recalled ones too.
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
  #counts(want: 1)
  #pause
  More
] <first>

#touying-recall(<first>, subslides: 1)
#touying-recall(<first>, subslides: 2)

#slide[
  *Last* \
  #counts(want: 1)
]
