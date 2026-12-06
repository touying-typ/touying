// A note panel on the bottom, a static slide with a numbered equation and a
// speaker note, and behind it an animated slide with a numbered equation of its
// own. The pages below are what plain Typst gives for the slides alone.
//
// Page 1, slide "One": body marker 1, equation (1), printed "equations 1,
//   footnotes 1 (want 1 and 1)". The note below the slide: "Note one" and its
//   equation numbered (2).
// Pages 2 and 3, slide "Two", subslide 1 and 2: body marker 2, equation (2),
//   printed "equations 2, footnotes 2 (want 2 and 2)", with "More" behind the
//   printed line on page 3. The panel below the slide is empty, the slide has no
//   note.

#import "/lib.typ": *
#import themes.simple: *

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    show-notes-on-second-screen: bottom,
    reset-footnote-number-per-slide: false,
  ),
)
#set text(size: 20pt)
#show footnote.entry: set text(size: 14pt)

#let counts(want) = context [
  equations #counter(math.equation).get().first(),
  footnotes #counter(footnote).get().first() (want #want and #want)
]

== One
$ a $
Body#footnote[one]
#counts(1)
#speaker-note[Note one $ n $]

== Two
$ b $
Body#footnote[two]
#counts(2)
#pause
More
