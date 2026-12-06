// With `show-bibliography-as-footnote` a citation is a footnote, and a citation
// that is still covered is no real footnote but a step of the footnote counter
// and a marker of the same width, which a show rule makes when the slide is laid
// out. The slide's own code shows no footnote there, only a citation. The
// subslide behind it has to start from the number the slide began with all the
// same, so the covered step is taken back, and a slide that only has citations
// is the hardest one: nothing else on it moves the counter.
//
// Every slide has its citations behind a pause or an `uncover`, in a different
// place, and some of them have plain footnotes too. Every slide writes down the
// footnote counter where it starts, which is the number of footnotes of the
// slides before it, each counted once, however many subslides they have.
//
// Two slides have a footnote that is always shown behind a covered citation, and
// write the counter down behind it. The covered citation has to take its number
// on the first subslide already, or the footnote behind it is numbered one lower
// there than where the citation is shown, so the record behind the footnote is
// the same on every subslide. The test runs under promoted warnings.

#import "/lib.typ": *
#import themes.simple: *
#import "../common.typ": *

#let bib-data = bytes(
  range(6)
    .map(index => (
      "@book{k"
        + str(index)
        + ", author={Name"
        + str(index)
        + "}, title={T}, publisher={P}, year={2000}}"
    ))
    .join("\n"),
)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    show-bibliography-as-footnote: true,
    reset-footnote-number-per-slide: false,
  ),
)
#set text(size: 9pt)

// Citations, footnotes and subslides of every slide, and for the slides that
// write the counter down in the middle, how many footnotes are in front of that
// record. The records at the start are compared with the footnotes of the slides
// before.
#let slides = (
  (cites: 1, notes: 0, subslides: 3),
  (cites: 2, notes: 0, subslides: 3),
  (cites: 1, notes: 1, subslides: 2),
  (cites: 1, notes: 1, subslides: 2, middle: 2),
  (cites: 0, notes: 0, subslides: 1),
  (cites: 2, notes: 2, subslides: 3, middle: 2),
  (cites: 0, notes: 0, subslides: 2),
)

#let get-footnotes-before(slide) = {
  let before = slides.slice(0, slide)
  before.map(part => part.cites + part.notes).sum(default: 0)
}

#let get-footnotes-in-middle(slide) = (
  get-footnotes-before(slide) + slides.at(slide).middle
)

#let record(slide) = context build-record(
  slide,
  counter(footnote).get().first(),
  group: "footnote",
)
#let record-middle(slide) = context build-record(
  slide,
  counter(footnote).get().first(),
  group: "middle",
)

#slide[
  #record(0)
  Text #pause @k0 #pause End
]

#slide[
  #record(1)
  A #pause @k1 #pause @k2
]

#slide[
  #record(2)
  A#footnote[plain] #pause @k3
]

#slide[
  #record(3)
  #uncover("2-")[See @k4]
  Shown#footnote[after the covered citation]
  #record-middle(3)
  #pause
  Second
]

#slide[
  #record(4)
  Static
]

#slide[
  #record(5)
  #uncover("2-")[See @k0]
  Shown#footnote[after the covered citation]
  #record-middle(5)
  #pause
  Two#footnote[behind a pause] #pause
  @k5
]

#slide[
  #record(6)
  #context {
    // The last slide reads its start, which is after every slide before it.
    assert.eq(counter(footnote).get(), (get-footnotes-before(6),))
  }
  Last #pause End
]

#bibliography(bib-data, title: none)

#check-records(
  get-footnotes-before,
  slides.map(part => part.subslides),
  group: "footnote",
)
#check-records(
  get-footnotes-in-middle,
  slides.filter(part => "middle" in part).map(part => part.subslides),
  group: "middle",
)
