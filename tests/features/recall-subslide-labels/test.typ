// The label of animated labelled content is on its last subslide only, so that a
// reference finds one element. Content is animated if it has a `#pause` or the like
// inside, a figure, an equation, a theorem, the result of a raw wrapper, a reducer.
// On the subslides before the last the label is not dropped but renamed to
// `<label:touying-subslide-N>` for the subslide N of the content, and
// `touying-recall(<label>, subslides: N)` shows what the content had on its
// subslide N, with the number it has there, like a reference to that element
// would. The subslides are those of the content itself, as its own pauses make
// them, and the first is the one where the content starts: a slide that covers
// the content before has no copy of it to recall there. The last subslide has the
// label itself, so `subslides:` of the last one finds that. Content that is not
// animated is the same on every subslide and only has the label of the option
// `label-only-on-last-subslide`, which has `context` for a reducer, so a static figure
// leaves no renamed labels, and
// a recall of one of its subslides is an error, see `frozen/errors`. Counters are
// not frozen here, so every subslide counts its figure.
//
// Compile-only: the asserts are the test.

#import "/lib.typ": *
#import themes.simple: *

#set math.equation(numbering: "(1)")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(enable-frozen-states-and-counters: false),
)

#let box-wrapper(self: none, body) = block(stroke: 1pt, body)

// Four pauses, so five subslides.
#slide[
  #figure([Fig #pause more], caption: [Fig])<fig>
  $ a #pause b $ <eq>
  #touying-fn-wrapper-raw(box-wrapper, [Wrapped #pause more])<wrapped>
  #touying-reducer(
    reduce: (..items) => block(stroke: 1pt, items.pos().join()),
    cover: it => hide(it),
    label: <drawn>,
    [Drawn],
    pause,
    [more],
  )
  #figure(rect(width: 1cm), caption: [Static])<static>
  #touying-fn-wrapper-raw(box-wrapper, [Static wrapper])<static-wrapped>
  #touying-reducer(
    reduce: (..items) => block(stroke: 1pt, items.pos().join()),
    cover: it => hide(it),
    label: <static-drawn>,
    [Still],
  )
]

// A label inside what a reducer reveals, like the label of a line of a list, is on
// the last subslide, and before it renamed as the labels of animated content are.
#slide[
  #touying-reducer(
    reduce: (..items) => block(items.pos().join()),
    cover: it => hide(it),
    [One <line-one>],
    pause,
    [Two <line-two>],
  )<after-call>
  #touying-reducer(
    reduce: (..items) => block(items.pos().join()),
    cover: it => hide(it),
    [Still],
  )<static-after-call>
]

// A slide with references to what it holds and to what it does not hold. Its
// copy has every label of the slide again, with the name of the copy at the end, and
// the references in the copy follow its own labels and leave the others.
#slide[
  #figure(rect(width: 1cm), caption: [Own])<own-fig>
  #figure(rect(width: 1cm), caption: [Other])<own-other>
  See @own-fig and @static, and #link(<own-other>)[the other].
] <own-slide>

#touying-recall(<own-slide>)

#slide[
  A recalled figure, the one of the first subslide and the one of the last:
  #touying-recall(<fig>, subslides: 1)<copy-one>
  #touying-recall(<fig>)<copy-last>
  #touying-recall(<fig>, subslides: 5)<copy-fig-last>
  #touying-recall(<eq>, subslides: 2)<copy-eq>
  #touying-recall(<wrapped>, subslides: 2)<copy-wrapped>
]

#slide[
  #context {
    let count(name) = query(label(name)).len()
    // The label itself is on the last subslide once, the earlier subslides have a
    // name of their own, and nothing is left over.
    // Each of them starts where the one before it stops, as the pauses of the
    // slide come one after the other, so the number of subslides before the last
    // is the number of subslides of the slide from its start.
    for (name, copies) in (
      ("fig", 4),
      ("eq", 3),
      ("wrapped", 2),
      ("drawn", 1),
    ) {
      assert.eq(count(name), 1, message: name)
      for subslide in range(1, copies + 1) {
        let renamed = name + ":touying-subslide-" + str(subslide)
        assert.eq(count(renamed), 1, message: renamed)
      }
      let after = name + ":touying-subslide-" + str(copies + 1)
      assert.eq(count(after), 0, message: after)
    }
    // Content that is not animated has its label once, and no other.
    for name in ("static", "static-wrapped", "static-drawn") {
      assert.eq(
        count(name),
        if name == "static-wrapped" { 5 } else { 1 },
        message: name,
      )
      assert.eq(count(name + ":touying-subslide-1"), 0, message: name)
    }
    // A label after the call of a reducer is on what it returns.
    assert.eq(count("after-call"), 1)
    assert.eq(count("after-call:touying-subslide-1"), 1)
    assert.eq(count("static-after-call"), 1)
    for name in ("line-one", "line-two") {
      assert.eq(count(name), 1, message: name)
      assert.eq(count(name + ":touying-subslide-1"), 1, message: name + " 1")
    }
    // The labels of a recalled slide, once for the slide and once for the copy.
    for name in ("own-fig", "own-other") {
      assert.eq(count(name), 1, message: name)
      assert.eq(count(name + ":touying-copy-1"), 1, message: name + " copy")
    }
    let targets = query(ref).map(it => str(it.target))
    assert.eq(targets.filter(name => name == "own-fig").len(), 1)
    assert.eq(targets.filter(name => name == "own-fig:touying-copy-1").len(), 1)
    assert.eq(targets.filter(name => name == "static").len(), 2)
    let links = query(link)
      .filter(it => type(it.dest) == label)
      .map(it => str(it.dest))
    assert.eq(links.filter(name => name == "own-other").len(), 1)
    assert.eq(links.filter(name => name == "own-other:touying-copy-1").len(), 1)
    assert.eq(count("copy-wrapped"), 1)
    assert.eq(count("copy-fig-last"), 1)
    // The copies hold the numbers of the elements they show.
    let at(name) = counter(figure.where(kind: image)).at(label(name))
    assert.eq(at("fig:touying-subslide-1"), (1,))
    assert.eq(at("fig:touying-subslide-2"), (3,))
    assert.eq(at("fig"), (9,))
    assert.eq(at("copy-one"), at("fig:touying-subslide-1"))
    assert.eq(at("copy-last"), at("fig"))
    assert.eq(at("copy-fig-last"), at("fig"))
    let eq-at(name) = counter(math.equation).at(label(name))
    assert.eq(eq-at("copy-eq"), eq-at("eq:touying-subslide-2"))
  }
]

// Content that the slide covers on its first subslides starts where it shows up,
// and its subslides are counted from there. The slide has three subslides, the
// figure starts on the second, so it has one copy of its own before the last. The
// cover of its caption is not part of what a query gives back, see
// `_recalled-caption-cover`; it is seen on the pages, not here.
#slide[
  Before
  #pause
  #figure([Late #pause more], caption: [Late])<late>
]

#slide[
  #touying-recall(<late>, subslides: 1)<late-one>
  #touying-recall(<late>, subslides: 2)<late-two>
  #context {
    let count(name) = query(label(name)).len()
    assert.eq(count("late"), 1)
    assert.eq(count("late:touying-subslide-1"), 1)
    assert.eq(count("late:touying-subslide-2"), 0)
    assert.eq(count("late-one"), 1)
    assert.eq(count("late-two"), 1)
  }
]
