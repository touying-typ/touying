// A citation that is still covered is not a real footnote, but a placeholder
// that takes its number. The footnote behind it must have the same number on
// the covered and the uncovered subslide, and the covered subslide must not
// show the entry of the citation. Every footnote marker and entry is written
// with the number it must have ("want N"), and the counter is printed next to it.
//
// Page 1, slide "Before": marker 1, entry "1 before want 1".
// Page 2, slide "Covered", subslide 1: no citation text, marker 3 on "Shown",
//   the only entry is "3 shown want 3", the printed counter is 3 (want 3). The
//   number 2 is used up by the covered citation and no entry 2 is shown.
// Page 3, slide "Covered", subslide 2: "See [2]", marker 3 on "Shown", entries
//   [2] Knuth ... and 3 "shown want 3", counter 3 (want 3).
// Page 4, slide "After": marker 4 "after want 4", counter 4 (want 4). Every
//   subslide of the slide before counted the two footnotes once.
// Page 5: the bibliography slide, nothing else.

#import "/lib.typ": *
#import themes.simple: *

#let bib-data = bytes(
  "@book{k, author={Knuth}, title={The Art}, publisher={P}, year={1968}}",
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    show-bibliography-as-footnote: true,
    reset-footnote-number-per-slide: false,
  ),
)
#set text(size: 24pt)
#show footnote.entry: set text(size: 18pt)

== Before
Before#footnote[before, want 1]

== Covered
#uncover("2-")[See @k] Shown#footnote[shown, want 3] \
#context [counter #counter(footnote).get().first(), want 3]

== After
After#footnote[after, want 4] \
#context [counter #counter(footnote).get().first(), want 4]

== Bibliography
#bibliography(bib-data, title: none)
