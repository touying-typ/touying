// A reducer's call style determines how its parsed items are handed back to
// `reduce`: one array argument is an array-body, while multiple positional
// arguments remain variadic even when the individual elements are arrays.

#import "/lib.typ": *
#import themes.simple: *

#show: simple-theme.with(config-common(new-section-slide-fn: none))

== One array body stays one array

#touying-reducer(
  reduce: items => {
    //one array argument in, one array argument back out: `reduce` takes a
    //single parameter, not `..items`, and the pause is gone from the body
    assert.eq(items, ("array-a", "array-b"))
    []
  },
  cover: item => {
    //an item unpacked from the array body is handed back wrapped again, so a
    //package that iterates its body still sees whole elements
    assert.eq(type(item), array)
    assert.eq(item.len(), 1)
    item
  },
  ("array-a", pause, "array-b"),
)

== Direct arguments stay variadic, including array-valued elements

#touying-reducer(
  reduce: (..items) => {
    let items = items.pos()
    //three positional arguments in, so the call stays variadic and the two
    //surviving elements arrive spread. Each is still the array it was written
    //as: being array-valued does not make this an array body
    assert.eq(items, (("direct-a",), ("direct-b",)))
    []
  },
  cover: item => {
    //a directly passed element is already whole, so it is covered as-is and
    //must not be wrapped a second time
    assert.eq(type(item), array)
    item
  },
  ("direct-a",),
  pause,
  ("direct-b",),
)

== Containers are put back together around all of their content

// A marker inside a container, like the `pause` in a list item's nested list,
// makes the reducer take the container apart and rebuild it. Whatever the
// container held has to come back: a body is one sequence however many pieces
// it has, and every child stays one child. The cover keeps everything shown,
// so the same has to hold on every subslide.

#let shown(item) = item

#touying-reducer(
  reduce: (..items) => {
    let items = items
      .pos()
      .filter(it => type(it) == content and it.func() == enum.item)
    //three list items in, three out, and the one with a nested list keeps the
    //text after its first piece and the whole nested list
    assert.eq(items.len(), 3)
    let nested = repr(items.at(1).body)
    for piece in ("two", "inner", "more") {
      assert(
        piece in nested,
        message: "list item lost `" + piece + "`: " + nested,
      )
    }
    []
  },
  cover: shown,
)[
  + one
  + *two* text
    + inner
    #pause
    + more
  + three
]

#touying-reducer(
  reduce: (..items) => {
    let stack = items.pos().find(it => it.func() == std.stack)
    //a child that holds a marker is still one child
    assert.eq(stack.children.len(), 3)
    assert("tail" in repr(stack.children.first()))
    []
  },
  cover: shown,
  stack([head #pause tail], [b], only("1-")[c]),
)

#touying-reducer(
  reduce: (..items) => {
    let fig = items.pos().find(it => it.func() == figure)
    //both fields of a figure survive, the body and the caption
    assert("body" in repr(fig.body))
    assert("tail" in repr(fig.caption.body))
    []
  },
  cover: shown,
  figure([body #pause], caption: [caption #pause tail]),
)

#touying-reducer(
  reduce: (..items) => {
    let strong = items.pos().find(it => it.func() == std.strong)
    //a container with one body keeps all of it
    assert("a" in repr(strong.body) and "b" in repr(strong.body))
    []
  },
  cover: shown,
  strong([a #pause b]),
)

#touying-reducer(
  reduce: (..items) => {
    let equation = items.pos().find(it => it.func() == math.equation)
    //a fraction keeps its denominator next to a numerator with a marker
    assert("denom" in repr(equation.body) or "c" in repr(equation.body))
    assert("c" in repr(equation.body.denom))
    []
  },
  cover: shown,
  $ (a pause + b) / c $,
)
