// Theorion lays the body of an environment out in a `context`, so a `#pause` in
// it is only seen when the environment is reduced: touying parses the body, and
// the environment gets the body of one subslide. The theorem number stays the
// same on every subslide, the next slide counts on from the last subslide, a
// covered part reserves its space, and the dry run agrees with the document, as
// the frozen check would warn otherwise. Labels after other raw wrappers land on
// what they return and keep a result inside a line.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import "../../features/frozen/common.typ": *
#import cosmos.clouds: *
#show: show-theorion
#set-inherited-levels(0)

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (theorem-counter,)),
)

#set text(size: 10pt)

#let theorem = touying-reduce.with(theorem)
#let lemma = touying-reduce.with(lemma)
#let proof = touying-reduce.with(proof)

#let numbered(body) = math.equation(block: true, numbering: "(1)", body)

#let read-counters() = (
  (theorem-counter.get)().first(),
  counter(math.equation).get().first(),
)

// The number of the environment it stands in.
#let build-number-record(slide) = context build-record(
  slide,
  (theorem-counter.get)().first(),
  group: "number",
)

// Where the content below an environment starts, on every subslide.
#let build-height-record(slide) = context build-record(
  slide,
  here().position().y,
  group: "height",
)

// The theorems and equations after each slide.
#let ends = ((2, 1), (3, 2), (5, 2), (6, 2))

== Pauses and a nested lemma

#context build-record(0, read-counters(), group: "start")
#theorem(title: "Outer")[
  #build-number-record(0)
  A statement. #pause
  #numbered[x = 1]
  #lemma[Inner #pause part] <inner>
]
#meanwhile
#build-height-record(0)
// The label reaches the lemma, on one subslide.
See @inner.
#context build-record(0, read-counters(), group: "end")

== A proof that ends with an equation

#context build-record(1, read-counters(), group: "start")
#theorem[Claim][#build-number-record(1) Shown at once.]
#numbered[y = x]
#proof[We have #pause $ a = b $]
#context build-record(1, read-counters(), group: "end")

== Uncover and only

#context build-record(2, read-counters(), group: "start")
#theorem[
  #build-number-record(2)
  #uncover("2-")[#lemma[Covered on the first]]
  #build-height-record(2)
  #only(1)[#lemma[Only on the first]]
  #uncover(3)[Covered until the last subslide.]
]
// The lemma of the first subslide only counts there.
#only(3)[#context build-record(2, read-counters(), group: "end")]

== The next slide

#context build-record(3, read-counters(), group: "start")
#theorem[#build-number-record(3) Next. #pause More.]
#context build-record(3, read-counters(), group: "end")

== Labels on other wrappers

// A label after any `touying-fn-wrapper-raw` lands on what it returns, and a
// result that stands in a line does not break it.
#let marked(body) = touying-fn-wrapper-raw(
  (self: none, body) => [*#body*#sym.dagger],
  body,
)
#let framed(body) = touying-fn-wrapper-raw(
  (self: none, body) => figure(body, caption: [Framed]),
  body,
)

Left #context build-record(4, here().position().y, group: "line")
#marked[a] <marked> #alert[b] <alerted>
#context build-record(4, here().position().y, group: "line") right.

#framed[c] <framed>
#uncover("1-")[#framed[d] <nested>]
See @framed and @nested.

#context {
  for name in (<marked>, <alerted>, <nested>, <framed>) {
    assert.eq(query(name).len(), 1, message: repr(name) + " is not there once")
  }
  // A figure is labelled on the last subslide only and the recalled copy has
  // no label of its own, so one label is left.
  assert.eq(query(<paused>).len(), 1)
  let line = query(<frozen-record>)
    .filter(record => record.value.group == "line")
    .map(record => record.value.value)
  assert.eq(line.len(), 2)
  assert.eq(
    line.first(),
    line.last(),
    message: "a labelled result breaks the line",
  )
}

== Recall of a labelled result

#framed[First #pause second] <paused>

== Recalled

// The recall finds what the label sits on.
#touying-recall(<paused>, subslides: 1)

#let subslides = (3, 2, 3, 2)
#check-records(
  slide => if slide == 0 { (0, 0) } else { ends.at(slide - 1) },
  subslides,
  group: "start",
)
#check-records(slide => ends.at(slide), (3, 2, 1, 2), group: "end")
#check-records(slide => (1, 3, 4, 6).at(slide), subslides, group: "number")

// A covered part keeps its place, so the content below it starts at the same
// height on every subslide.
#context {
  let records = query(<frozen-record>).filter(record => (
    record.value.group == "height"
  ))
  assert.eq(records.len(), 6, message: "expected one height per subslide")
  for slide in (0, 2) {
    let heights = records
      .filter(record => record.value.slide == slide)
      .map(record => record.value.value)
    assert(
      heights.all(height => height == heights.first()),
      message: "slide " + str(slide) + " moves: " + repr(heights),
    )
  }
}
