// The panel of a speaker note beside the slide must not change the numbers of
// the slides. An equation and a footnote in a note are numbered after the ones of
// their slide and taken back, so the next slide does not see them. The slides and
// the notes have a numbered equation and a footnote each. Every slide prints the
// counters after its own equation and footnote, with the value that plain Typst
// gives for the slides alone ("want N").
//
// Page 1, slide "One", subslide 1 of 2: body "Body" with marker 1, equation
//   numbered (1), printed "equations 1, footnotes 1 (want 1 and 1)". Panel on the
//   right: "Note one", the note equation numbered (2), and "footnote" with
//   marker 2 (the note's footnote follows the one of the slide).
// Page 2, slide "One", subslide 2 of 2: the same as page 1, and "More" behind the
//   printed line.
// Page 3, slide "Two": body marker 2, equation (2), printed "equations 2,
//   footnotes 2 (want 2 and 2)". Panel: "Note two", the equation numbered (3),
//   "footnote" with marker 3. The footnote of the note of the slide before did
//   not move the slide: marker 2, not 3.

#import "/lib.typ": *
#import themes.simple: *

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    show-notes-on-second-screen: right,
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
#speaker-note[Note one $ n $ footnote#footnote[in note one]]
#pause
More

== Two
$ b $
Body#footnote[two]
#counts(2)
#speaker-note[Note two $ n $ footnote#footnote[in note two]]
