// Footnote bibliographies (`show-bibliography-as-footnote`) keep converging and
// keep locating their citations. The scenarios share the deck-wide setup.
//
// Compile-only: the assertion is that the document compiles without a warning,
// which only holds under `tt run --warnings promote`, as CI runs it for this
// test; a plain `tt run` catches the compile error of the page boundary scenario only.
// Keep the test free of any other warning source.
//
// Scenario: a bibliography that overflows its slide (#395).
//   A footnote bibliography made the document fail to converge once the
//   bibliography at the end overflowed its slide, with
//     warning: document did not converge within five attempts
//     warning: query for elements labelled `<pdfpc>` did not stabilize
//   The old mechanism took the bibliography as a value and re-emitted the
//   entries through `magic.bibliography()`, which fed layout back into the
//   footnote pass; a real `#bibliography(..)` call converges. The trigger is
//   layout-sensitive: the old code warned at a bibliography text size of 20pt
//   and from 32pt up, but not at 17/18/24/28pt. 38pt is the reporter's own
//   "Case 8". The bibliography has to overflow the slide.
//
// Scenario: a citation at the page boundary (#395).
//   A citation whose footnote wraps to two lines failed with "citation could
//   not be located" when the slide could hold the text but not the text plus
//   that footnote. The footnote label used to contain the page number, and a
//   label is part of an element's location, so a citation that moved to the
//   next page got a new location, rendered empty, and the layout never settled.
//   The trigger is a window of heights (240-254pt for this theme and entry)
//   that moves with the theme, the fonts or the entry, so each slide puts the
//   citation at a different height. The entries have to be long enough that
//   their footnotes wrap. The slides at the end cite the same three keys on both
//   sides of the automatic page break, some of them animated, and the deck has
//   to settle within five iterations.
//
// Scenario: one key cited again after a slide or subslide at the page break (#395).
//   Every slide cites the same key and the heights put the citation where the
//   slide holds the text but not the text plus the two-line footnote. The
//   footnote of a citation is named after the slide and subslide it is on, so
//   its label does not wait for a query over the other slides, which took more
//   than five iterations to settle. The name has the kind of the slide and the
//   position of what makes it, so the deck has a slide of every kind: made by a
//   heading, a `---`, a `#pagebreak()`, a `#slide` call after content, a
//   callback slide, a title slide, a `touying-set-config` and a styled block
//   with and without a slide break in it, a recalled copy, and the appendix.
//   The assert in `call-slide-fn-and-reset` fails if a kind is missing, and two
//   slides that share a name make the deck warn. A slide has a header that
//   cites the key of its body. `focus-slide` is not in the deck: a citation in
//   it makes the frozen footnote check warn with or without the same key, which
//   this fix does not touch.

#import "/lib.typ": *
#import themes.simple: *

#let bib-file = bytes(
  "@book{knuth1,
    title={The Art of Computer Programming1},
    author={Donald E. Knuth},
    year={1968},
    publisher={Addison-Wesley},
  }
  @article{knuth2,
    title = {{A model for sedimentation in inhomogeneous media. I. Dynamic density gradients from sedimenting co-solutes}},
    year = {2004},
    journal = {Biophysical Chemistry},
    author = {Schuck, Peter},
    number = {1-3},
    month = {3},
    pages = {187--200},
    volume = {108},
    publisher = {Elsevier},
    doi = {10.1016/J.BPC.2003.10.016},
    issn = {0301-4622},
  }
  @book{knuth3, title={The Art of Computer Programming3}, author={Donald E. Knuth}, year={1968}, publisher={Addison-Wesley}}
  @book{knuth4, title={The Art of Computer Programming4}, author={Donald E. Knuth}, year={1968}, publisher={Addison-Wesley}}
  @book{knuth5, title={The Art of Computer Programming5}, author={Donald E. Knuth}, year={1968}, publisher={Addison-Wesley}}
  @book{knuth6, title={The Art of Computer Programming6}, author={Donald E. Knuth}, year={1968}, publisher={Addison-Wesley}}",
)

#let heights = range(220, 276, step: 2)

#let window = range(232, 262, step: 6)
#let near-break(height) = [#v(height * 1pt) Text @b]

#let make-entry(key) = (
  "@article{"
    + key
    + ", title = {A Deliberately Long Article Title So That the Full Citation in the Footnote Wraps Onto a Second Line}, author = {Doe, Jane and Roe, Richard and Moe, Mary and Poe, Edgar}, date = {2005-01}, journaltitle = {Journal of Examples}, volume = {4}, number = {1}, pages = {2--2}}"
)

#let bib-data = bytes(
  (heights.map(height => "k" + str(height)) + ("a", "b", "c"))
    .map(make-entry)
    .join("\n"),
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    show-bibliography-as-footnote: true,
    breakable: true,
    //detect-overflow: true, //leave at auto instead
    clip: true,
  ),
)

// The very first slide, which a styled block with a heading follows.
#near-break(246)
#[
  #set text(size: 18pt)
  == First styled
  #near-break(244)
]

// Scenario: a bibliography that overflows its slide (#395)
= Intro

== Slide 1

Some cited content. @knuth1
This is another citation @knuth2

#cite(<knuth3>, form: "prose")

== Slide 2

This is third citation @knuth4
And an old one again @knuth5

== Slide 3

This is the third slide @knuth6

== References

test

#text(size: 38pt)[
  #bibliography(bib-file, style: "american-chemical-society")
]

// Scenario: a citation at the page boundary (#395)

#for height in heights [
  == Slide at #height pt

  #v(height * 1pt)
  Text #cite(label("k" + str(height)))
]

#for (index, height) in range(150, 262, step: 14).enumerate() [
  == Repeated #index

  #v(height * 1pt)
  Before the break #cite(<a>) and #cite(<b>).
  #v((200 + calc.rem(index * 37, 160)) * 1pt)
  #if calc.odd(index) [#pause]
  After the break #cite(<a>) and #cite(<c>) and #cite(<b>).
  #lorem(30)
]

// Scenario: one key cited again after a slide or subslide at the page break (#395)


#for height in range(220, 276, step: 4) [
  == Same key at #height pt

  #near-break(height)
]

// Slides of every kind, the same key at the page break on each of them.
= Kinds

#for height in window {
  near-break(height)
  slide[#near-break(height)]
}

#for height in window {
  near-break(height)
  [---]
  slide[#near-break(height)]
}

#for height in window [
  #near-break(height)
  ---
]

#for height in window [
  #near-break(height)
  #pagebreak()
]

#for height in window {
  slide(repeat: 2, self => [#near-break(height) #only("2")[again @b]])
}

#for height in window {
  title-slide(near-break(height))
}

#for height in window {
  near-break(height)
  touying-set-config(config-common(freeze-slide-counter: false))[
    == Config at #height pt
    #near-break(height)
  ]
}

#for height in window {
  near-break(height)
  touying-set-config(config-common(freeze-slide-counter: false))[
    #near-break(height)
  ]
}

#for height in window [
  #[
    #set text(size: 18pt)
    == Styled at #height pt
    #near-break(height)
  ]
]

#for height in window {
  near-break(height)
  [
    #set text(size: 18pt)
    == Styled break at #height pt
    #near-break(height)
  ]
}

// The header cites the key of the body, so the two share the footnote on a page,
// far from the break, so that a slide does not run over two pages.
#for height in range(60, 90, step: 6) {
  touying-set-config(config-page(header: [Header @b]))[
    == Header at #height pt
    #near-break(height)
  ]
}

== Same key animated

#v(248pt)
Text @b
#pause
more @b
#pause
even more @b

== Recalled <recalled>

#v(246pt)
Text @b
#pause
more @b

== Nested

- one @b
  - nested @b
#pause
#table(
  columns: 2,
  [x @b], [y @b],
)

#touying-recall(<recalled>)
#touying-recall(<recalled>, subslides: 1)

== Before the appendix

#near-break(246)

#show: appendix

#for height in window [
  == Appendix at #height pt

  #near-break(height)
]

#bibliography(bib-data, style: "ieee")
