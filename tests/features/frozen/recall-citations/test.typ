// A recalled slide is a slide of its own for the citations in it: its footnotes
// are named after the copy, so that the copy does not take the footnote of the
// slide it copies, and the deck still settles. Every copy has footnotes of its
// own where the slide has them.
//
// Compile-only: the assertion is that the document compiles without a warning,
// which only holds under `tt run --warnings promote`, as CI runs it for this
// test. The stress deck of `issues/footnote-bibliography` has no layout pass left
// for a recall, so the copies are tested here.

#import "/lib.typ": *
#import themes.simple: *

#set text(size: 16pt)

#let bib-data = bytes(
  "@book{knuth, title={The Art of Computer Programming}, author={Donald E. Knuth}, year={1968}, publisher={Addison-Wesley}}",
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(show-bibliography-as-footnote: true),
)

= Intro

== Cited <cited>

Text @knuth
#pause
more @knuth

== Copies

#touying-recall(<cited>)
#touying-recall(<cited>, subslides: 1)

== References

#bibliography(bib-data)

#context {
  // The slide makes footnotes on its two pages, and each copy makes its own.
  let made = query(touying-select-real(footnote)).len()
  assert(made >= 2 + 2 + 1, message: "a copy has no footnote of its own")
}
