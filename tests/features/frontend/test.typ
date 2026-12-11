#import "/lib.typ": *
#import themes.simple: *

// A frontend that replaces the pages of the slides, which pins what an export package builds on.
// The slides are laid out as blocks of one flow; `emit-page` is called for each subslide, the core
// steps the unit counter, and the frontend's config holds only what the user gave.
#let unit = <frontend-test-unit>

#let fake = (
  select: () => true,
  emit-page: (self: none, page: (:), dry-run: none, body) => {
    [#metadata(self.subslide)#unit]
    // Where `page-link` leads: an anchor for each unit, named by its number.
    context [#metadata(none)#label("frontend-test-page-" + str(utils.unit-counter.get().first()))]
    block(width: 100pt, height: 400pt, clip: true, body)
    dry-run
  },
  wrap: (self: none, body) => {
    // The merged config reaches `wrap`, with what the frontend's own config added.
    assert("emit-page" in self)
    assert.eq(self.breakable, false)
    body
  },
  config: given => {
    // Without the defaults: a setting the user did not make is not there.
    assert("breakable" not in given)
    (breakable: false, page-link: number => label("frontend-test-page-" + str(number)))
  },
)

#show: simple-theme.with(config-common(frontend: fake, new-section-slide-fn: none))

= Section

== One

First. #lr-navigation(mode: "both") #pause Second.

== Two

Only.

#context {
  // Three subslides, so three calls of `emit-page`, in order.
  assert.eq(query(unit).map(it => it.value), (1, 2, 1))
  // The core steps the counter once per page that the frontend made.
  assert.eq(utils.unit-counter.final().first(), 3)
  // Pages are not real here, so a location is resolved by its unit.
  let page-of = utils.get-page-resolver()
  assert.eq(page-of(query(unit).first().location()), 1)
  assert.eq(page-of(query(unit).last().location()), 3)
}

#context {
  // `lr-navigation` links to the units through `page-link`, not to `(page: n)` destinations that this
  // frontend has no such thing as. On unit 1 and 2 of "One": previous page and subslide stay at the
  // first, next subslide is the second, next page the third.
  let dests = query(link).map(it => it.dest).filter(dest => type(dest) == label).map(str)
  assert.eq(dests.len(), 8)
  assert.eq(dests.slice(0, 4), ("frontend-test-page-1", "frontend-test-page-1", "frontend-test-page-2", "frontend-test-page-3"))
  assert.eq(dests.slice(4), ("frontend-test-page-1", "frontend-test-page-1", "frontend-test-page-3", "frontend-test-page-3"))
}
