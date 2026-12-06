// A note-style citation, like the CSL style "chicago-notes", makes a footnote that
// Typst only creates once the bibliography has been laid out, later than an
// ordinary footnote, and the footnote numbering continues across the slides. The
// deck then needs all five layout passes that Typst makes. Touying rewinds the
// footnote counter on a later subslide by taking back the footnotes of the
// subslide before, which the document has as soon as Typst made them.
//
// This is a compile-only tytanic test without `ref/*.png`. The records of the
// other tests of this folder lag one pass behind, which a deck that needs all five
// cannot afford, so every check is a live one that only warns, and only warnings of
// the last pass are reported. The test fails if the compile emits any warning, a
// wrong number, the check of touying that a slide ends with the footnote counter
// that its dry run has, or Typst's own "did not converge". That only holds under
// `tt run --warnings promote`, which CI runs for the tests of this folder.

#import "/lib.typ": *
#import themes.simple: *
#import "/src/extern.typ": warning

#let bib-data = bytes(
  "@book{knuth, author={Knuth}, title={The Art}, publisher={P}, year={1968}}",
)

#set cite(style: "chicago-notes")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(reset-footnote-number-per-slide: false),
)

// What the footnote counter has to be here, on every subslide of the slide.
#let expect(number) = context {
  let value = counter(footnote).get().first()
  if value != number {
    warning(
      "the footnote counter is "
        + str(value)
        + " where "
        + str(number)
        + " was expected",
    )
  }
}

// A slide before the citations starts the count, so that the change of the
// counter is not in a slide that has a citation itself.
== Start

#counter(footnote).update(0)

== One

#expect(0)
A citation @knuth
#pause
and more.

== Two

#expect(1)
A citation @knuth and a footnote#footnote[plain]
#pause
and more.

// The footnote behind the pause is covered on the first subslide, which makes a
// step of the counter and a marker of the same width.
== Three

#expect(3)
A citation @knuth
#pause
and a footnote that is covered at first#footnote[covered]

== Four

#expect(5)
Nothing new
#pause
and more.

== References

#bibliography(bib-data, title: none)
