// A header and a footer, each with a footnote, and the footer with a numbered
// equation, are laid out on every page, and what they make counts once for the
// slide, however many subslides it has, and once more for every page that the last
// subslide runs over. Every subslide of a slide must start from the same numbers.
// With `reset-footnote-number-per-slide`, on by default, the header of the first
// page of a slide restarts the footnote counter, so the header footnote is 1; a
// slide with the reset off continues from the slide before. The header and the
// footer are drawn large and black, but Typst draws no entry for a footnote in a
// header, so only its marker shows. Every footnote entry in the body says the
// number it must have ("want N"), and the printed line says the page and the
// counters at that place, with the values plain Typst gives.
//
// Pages 1 and 2, slide "Reset" (two subslides, reset on): header "Head" with
//   marker 1, body "A" with marker 2 (entry "body, want 2"), "equations 0,
//   footnotes 2 (want 0 and 2)", the same on both pages. Page 2 adds the word B.
//   The footer is "Foot f (1)" with marker 3 on both pages.
// Page 3, slide "Continue" (reset off), subslide 1 (one page): the slide before
//   left 3 footnotes and 1 equation, so the header marker is 4, the body marker 5
//   (entry "body, want 5"), "equations 1, footnotes 5 (want 1 and 5)"; footer "f
//   (2)" with marker 6.
// Page 4, subslide 2, first of two pages: the same as page 3, and "Last subslide"
//   with lines 0 to 9 behind it. The footer is the same as on page 3.
// Page 5, subslide 2, second page: header marker 7 (the page has a header, which
//   makes another footnote behind the footer of the page before), the lines 10 to
//   13 and "equations 2, footnotes 7 (want 2 and 7)"; footer "f (3)" with marker 8.
// Page 6, slide "Again" (reset on again): header marker 1, body marker 2 (entry
//   "body, want 2"), "equations 3, footnotes 2 (want 3 and 2)"; footer "f (4)"
//   with marker 3.

#import "/lib.typ": *
#import themes.simple: *

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  header: text(size: 1.8em, fill: black)[Head#footnote[header]],
  footer: text(
    size: 1.4em,
    fill: black,
  )[Foot #box(width: 8em, math.equation(block: true, numbering: "(1)", [f]))#footnote[foot]],
)
#set text(size: 20pt)
#show footnote.entry: set text(size: 14pt)

#let counts(
  equations,
  footnotes,
) = context [
  #assert.eq(
    (counter(math.equation).get().first(), counter(footnote).get().first()),
    (equations, footnotes),
  )
  page #here().page(): equations #counter(math.equation).get().first(), footnotes #counter(footnote).get().first() (want #equations and #footnotes)
]

#slide[
  A#footnote[body, want 2] \
  #counts(0, 2)
  #pause
  B
]

#slide(config: config-common(reset-footnote-number-per-slide: false))[
  A#footnote[body, want 5] \
  #counts(1, 5)
  #pause
  #only(2)[
    Last subslide
    #for i in range(14) [\ Line #i]
    #counts(2, 7)
  ]
]

#slide[
  A#footnote[body, want 2] \
  #counts(3, 2)
]
