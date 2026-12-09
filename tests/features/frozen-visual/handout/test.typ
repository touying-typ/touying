// A handout is the presentation with the pages that are not selected taken out,
// so a page shows what the same page of the presentation shows, and a slide
// behind a slide whose last subslide is not shown starts from where the
// presentation leaves it. Three slides: One shows its first subslide only, Two its
// last (the default), Three is static. Every page prints the counters at the end
// of its step. The expected values below were taken from the pages of the same
// deck compiled as a presentation (`handout: false`, 6 pages: One 3, Two 2, Three
// 1).
//
// Page 1, slide One, step 1 (page 1 of the presentation): equations 1, figures 0,
//   footnotes 0; equation (1).
// Page 2, slide Two, step 2 (page 5 of the presentation): equations 5, figures
//   2, footnotes 2; equations (4) and (5), "Figure 2: e", marker 2. The three
//   equations of slide One, and its figure and footnote, were counted although
//   its last subslides are not in the handout.
// Page 3, slide Three (page 6 of the presentation): equations 6, figures 2,
//   footnotes 2; equation (6).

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
// What the counters hold at the end of step `k`, shown on subslide `k` only. The
// pages that the handout shows assert the numbers of the presentation, as
// `(equations, figures, footnotes)`.
#let rec(k, want: none) = only(
  k,
  context [
    #if want != none {
      assert.eq(
        (
          counter(math.equation).get().first(),
          counter(figure.where(kind: image)).get().first(),
          counter(footnote).get().first(),
        ),
        want,
      )
    }
    step #k: equations #counter(math.equation).get().first(), figures #counter(figure.where(kind: image)).get().first(), footnotes #counter(footnote).get().first()
  ],
)

// The first subslide only.
#slide(config: config-common(handout-subslides: 1))[
  *One* \
  $ a $
  #rec(1, want: (1, 0, 0))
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
  #rec(2, want: (5, 2, 2))
]

#slide[
  *Three* \
  $ h $
  #rec(1, want: (6, 2, 2))
]
