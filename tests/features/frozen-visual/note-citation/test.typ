// A note-style citation (the CSL style "chicago-notes") makes a footnote of its
// own, which Typst only creates once the bibliography is laid out. With the
// footnote numbering continuing across the slides, every page must show the
// number that plain Typst gives, with one footnote for the citation and one for
// each plain footnote, counted once however many subslides a slide has. Every
// plain footnote is written with its number ("want N"), and the counter is
// printed where it can be read.
//
// Page 1, slide "Before": marker 1, entry "1 before, want 1".
// Page 2, slide "Cited", subslide 1: "A citation" with marker 2 and the entry
//   2 Knuth ...; the plain footnote is still covered, so no entry 3. The
//   printed counter is 2 (want 2).
// Page 3, slide "Cited", subslide 2: marker 2 on the citation and marker 3 on
//   "a plain footnote"; entries 2 Knuth ... and 3 "plain, want 3". Counter 3.
//   KNOWN BUG: the entry 2 should be the same full note as on page 2, "Knuth,
//   The Art (P, 1968).", as plain Typst gives for a single citation. The second
//   subslide lays the citation out a second time, so the CSL style takes it for
//   a repeated citation and prints the short form "Knuth, The Art.". The numbers
//   are right.
// Page 4, slide "Plain": marker 4 "later, want 4" and counter 4 (want 4).
// Page 5: the bibliography slide.

#import "/lib.typ": *
#import themes.simple: *

#let bib-data = bytes(
  "@book{k, author={Knuth}, title={The Art}, publisher={P}, year={1968}}",
)

#set cite(style: "chicago-notes")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(reset-footnote-number-per-slide: false),
)
#set text(size: 24pt)
#show footnote.entry: set text(size: 18pt)

== Before
Before#footnote[before, want 1]

== Cited
A citation @k
#pause
and a plain footnote#footnote[plain, want 3] \
#context [counter #counter(footnote).get().first(), want 2 then 3]

== Plain
Later#footnote[later, want 4] \
#context [counter #counter(footnote).get().first(), want 4]

== Bibliography
#bibliography(bib-data, title: none)
