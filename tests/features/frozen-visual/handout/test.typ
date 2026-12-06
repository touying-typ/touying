// A handout is the presentation with the pages that are not selected taken out,
// so a page shows what the same page of the presentation shows, and a slide
// behind a slide whose last subslide is not shown starts from where the
// presentation leaves it. Four slides: One shows its first subslide only, Two
// its last (the default), Three its first only, Four is static. Every page
// prints the counters at the end of its step. The expected values below were
// taken from the pages of the same deck compiled as a presentation
// (`handout: false`, 8 pages: One 3, Two 2, Three 2, Four 1).
//
// Page 1, slide One, step 1 (page 1 of the presentation): equations 1, figures 0,
//   footnotes 0; equation (1).
// Page 2, slide Two, step 2 (page 5 of the presentation): equations 5, figures
//   2, footnotes 2; equations (4) and (5), "Figure 2: e", marker 2. The three
//   equations of slide One, and its figure and footnote, were counted although
//   its last subslides are not in the handout.
// Page 3, slide Three, step 1 (page 6 of the presentation): equations 6, figures
//   3, footnotes 2; equation (6), "Figure 3: f".
// Page 4, slide Four (page 8 of the presentation): equations 8, figures 3,
//   footnotes 3; equation (8). Slide Three counted its second step, equation
//   (7) and footnote 3, though only its first page is in the handout.

#import "/lib.typ": *
#import themes.simple: *

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    handout: true,
    reset-footnote-number-per-slide: false,
  ),
)
#set text(size: 20pt)

#let fig(name) = figure(rect(width: 1cm, height: 3mm), caption: [#name])
// What the counters hold at the end of step `k`, shown on subslide `k` only.
#let rec(k) = only(
  k,
  context [step #k: equations #counter(math.equation).get().first(), figures #counter(figure.where(kind: image)).get().first(), footnotes #counter(footnote).get().first()],
)

// The first subslide only.
#slide(config: config-common(handout-subslides: 1))[
  *One* \
  $ a $
  #rec(1)
  #pause
  $ b $ #fig("b") Word#footnote[b]
  #rec(2)
  #pause
  $ c $
  #rec(3)
]

// The last subslide, which is the default.
#slide[
  *Two* \
  $ d $
  #rec(1)
  #pause
  $ e $ #fig("e") Word#footnote[e]
  #rec(2)
]

// The first subslide again.
#slide(config: config-common(handout-subslides: 1))[
  *Three* \
  $ f $ #fig("f")
  #rec(1)
  #pause
  $ g $ Word#footnote[g]
  #rec(2)
]

#slide[
  *Four* \
  $ h $
  #rec(1)
]
