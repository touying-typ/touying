// Overflow detection of `breakable: false` on slides with a ctheorems 2.x
// environment. Such a slide is measured without its environments and its height
// is read between two marks in the real document, see `page-container`. The
// warnings cannot be asserted by Tytanic, so `.github/scripts/breakable-overflow.sh` compiles this deck and
// reads them.
//
// Page 1 overflows with an environment on it, pages 2 and 3 fit and have an
// animated environment, pages 4 and 5 overflow with one. An environment that
// overflows alone is not reported, which no slide here depends on.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/ctheorems:2.0.0": *
#import thm-themes.ams: *

#show: thm-rules
#show: simple-theme.with(aspect-ratio: "16-9", config-common(breakable: false))

#slide[
  #theorem[A][x]
  #lorem(1500)
]

#slide[
  #theorem[B][y]
  #pause
  Fits.
]

#slide[
  #theorem[C][z]
  #pause
  #for index in range(60) [- Item #index]
]
