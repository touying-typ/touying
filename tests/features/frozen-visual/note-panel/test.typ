// The panel of a speaker note beside the slide must not change the numbers of
// the slides. An equation in a note is numbered after the equation of its slide,
// with the numbering the note sets if it sets one, and is taken back, so the next
// slide does not see it. A footnote in a note counts on after the footnote of its
// slide and is taken back too. The slides have a numbered equation and a footnote
// each, the notes have an equation and a footnote too. Every slide prints the
// counters after its own equation and footnote, with the value that plain Typst
// gives for the slides alone ("want N"), and asserts them. The panel is at the
// bottom, and a static slide with a note stands in front of an animated slide
// with a numbered equation and no note of its own. The test runs under promoted
// warnings.
//
// Page 1, slide "One", subslide 1 of 2: body "Body" with marker 1, equation
//   numbered (1), printed "equations 1, footnotes 1 (want 1 and 1)". Panel below
//   the slide: "Note one", the note equation numbered (2), and "footnote" with
//   marker 2 (the note's footnote follows the one of the slide).
// Page 2, slide "One", subslide 2 of 2: the same as page 1, and "More" behind the
//   printed line.
// Page 3, slide "Two", static: body marker 2, equation (2), printed "equations 2,
//   footnotes 2 (want 2 and 2)". Panel: "Note two", the equation numbered [3] by
//   the note's own numbering, "footnote" with marker 3. The equation and the
//   footnote of the note of the slide before did not move the slide: equation (2)
//   and marker 2, not (3) and 3.
// Pages 4 and 5, slide "Three", subslide 1 and 2: body marker 3, equation (3),
//   printed "equations 3, footnotes 3 (want 3 and 3)", with "More" behind the
//   printed line on page 5. The panel below the slide is empty, the slide has no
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

#let counts(
  want,
) = context [
  #assert.eq(
    (counter(math.equation).get().first(), counter(footnote).get().first()),
    (want, want),
  )
  equations #counter(math.equation).get().first(), footnotes #counter(footnote).get().first() (want #want and #want)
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
#speaker-note[
  #set math.equation(numbering: "[1]")
  Note two $ n $ footnote#footnote[in note two]
]

== Three
$ c $
Body#footnote[three]
#counts(3)
#pause
More
