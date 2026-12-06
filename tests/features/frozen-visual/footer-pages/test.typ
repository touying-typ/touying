// The footer is laid out on every page of a subslide that runs over several
// pages, so an equation and a footnote in it count once for each page, and the
// next slide starts behind the pages of the last subslide. Every subslide of a
// slide starts from the same numbers. The footer has a numbered equation "f"
// and a footnote, and every line printed in the body says the page and the
// counters at that place, with the value plain Typst gives in "want".
//
// Page 1, slide "One", subslide 1 (one page): "page 1: equations 0, footnotes 0
//   (want 0 and 0)"; footer "Foot f (1)" with marker 1.
// Page 2, slide "One", subslide 2, first of two pages: "Last subslide" and lines
//   0 to 11 after "page 2: equations 0, footnotes 0 (want 0 and 0)", the same
//   start as page 1; footer (1) with marker 1.
// Page 3, subslide 2, second page: lines 12 and 13 and "page 3: equations 1,
//   footnotes 1 (want 1 and 1)", behind the footer of page 2; footer (2) with
//   marker 2.
// Pages 4 and 5, slide "Two", subslide 1 and 2 (one page each): "equations 2,
//   footnotes 2 (want 2 and 2)" at the start, behind the two footers of the
//   last subslide of "One", and again on page 5 behind the pause; the footer is
//   (3) with marker 3 on both pages.

#import "/lib.typ": *
#import themes.simple: *

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  footer: text(
    size: 1.4em,
    fill: black,
  )[Foot #box(width: 8em, math.equation(block: true, numbering: "(1)", [f]))#footnote[foot]],
  config-common(reset-footnote-number-per-slide: false),
)
#set text(size: 20pt)

#let counts(
  want,
) = context [page #here().page(): equations #counter(math.equation).get().first(), footnotes #counter(footnote).get().first() (want #want and #want)]

== One
#counts(0)
#only(2)[
  Last subslide
  #for i in range(14) [\ Line #i]
  #counts(1)
]

== Two
#counts(2)
#pause
#counts(2)
