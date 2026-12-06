// A footnote in the header of every page must have the same number on every
// subslide of its slide. With `reset-footnote-number-per-slide`, on by default,
// the header of the first page of a slide restarts the counter, so the header
// footnote is 1 and the footnote of the body is 2 on every subslide. A slide
// with the reset off continues from the slide before. The header is drawn large
// and black, its footnote entry is not drawn by Typst for a header, so only its
// marker shows. Every body entry says which number it must have ("want N"), and
// the counter is printed in the body.
//
// Pages 1 to 3, slide "Reset" (three subslides, reset on): header "Head" with
//   marker 1, body "A" with marker 2 (entry "body, want 2"), printed counter 2
//   (want 2), the same on all three pages. Pages 2 and 3 add the words B and C
//   behind the counter line.
// Pages 4 and 5, slide "Continue" (two subslides, reset off): the slide before
//   left 2, so the header marker is 3 and the body marker 4 (entry "body, want
//   4"), printed counter 4 (want 4), the same on both pages. Page 5 adds B.
// Page 6, slide "Again" (reset on again): header marker 1 and body marker 2,
//   as on page 1.

#import "/lib.typ": *
#import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  header: text(size: 1.8em, fill: black)[Head#footnote[header]],
)
#set text(size: 24pt)
#show footnote.entry: set text(size: 18pt)

#let body(want) = [
  A#footnote[body, want #want] \
  #context [counter #counter(footnote).get().first(), want #want]
]

#slide[
  #body(2)
  #pause
  B
  #pause
  C
]

#slide(config: config-common(reset-footnote-number-per-slide: false))[
  #body(4)
  #pause
  B
]

#slide[
  #body(2)
]
