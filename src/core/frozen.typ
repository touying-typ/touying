// Frozen states and counters.
//
// A slide body is laid out once per subslide, so every counter or state it
// changes moves on once per subslide. Each later subslide has to start from the
// value the slide started with.
//
// That value cannot be read from the item itself: a read returns the value of
// the previous layout pass and Typst stops after five, so a chain of reads needs
// one pass for every slide in it. It comes from a dry run instead. Every slide
// from the first animated one to the end is laid out once more, hidden, in one
// region at the end of the last slide. Nothing in that region is rewound, so its
// values do not depend on any read, and every subslide copies the value it needs
// from it.
//
// The dry run keeps of a slide only what changes a frozen item, as the rest
// would show up a second time in every query of the document. What a `context`
// makes cannot be kept, as it would carry its labels and a reference to one of
// them would be ambiguous, and no show rule can remove a label. The elements it
// makes for the counters of equations, figures, footnotes and headings are
// counted in the document instead. Any other change in a `context` has to be announced with
// `touying-notify-contextual-update`, and is called again in the dry run.
//
// The document holds only the subslides a handout shows, so the dry run replays
// the others from the slide's content.

#import "tree.typ"
#import "../extern.typ": warning

/// Numbers the slides in document order, so that a slide can find its own marker
/// in the dry run.
#let _slide-ordinal = counter("touying-frozen-slide-ordinal")

/// The steps of `_slide-ordinal`, one where every slide starts, at its marker.
/// They are found instead of the markers where only the place is needed, as the
/// value of a marker changes with every edit of its slide.
#let _slide-ordinal-steps = tree.typst-builtin-counter-update.where(
  key: _slide-ordinal.update(0).key,
)

/// Left right before the dry run, so that a query can stop where the real document
/// ends.
#let _dry-run-start-marker = <touying-dry-run-start>

/// What to select to find only what is in the document and not in the dry run,
/// which holds hidden copies of headings, for example, when a Theorion counter is
/// frozen. Use it like the selector it takes, in `query`: a query for the headings
/// is `query(touying-select-real(heading))`. Where there is no dry run, it selects the
/// same as `target`.
///
/// - target (selector, function, label): What to select.
///
/// -> selector
#let touying-select-real(target) = selector(target).before(
  _dry-run-start-marker,
)

/// Left at the start of every slide, carrying what the dry run needs from it.
#let _slide-start-marker = <touying-frozen-slide-start>

/// The marker in the dry run where the slide with this ordinal starts.
#let _build-dry-run-marker(ordinal) = label(
  "touying-frozen-dry-run-" + str(ordinal),
)

/// The labels of the steps that stand in for a footnote that is covered. The
/// parser leaves the first in the content of the slide, `bibliography-as-footnote`
/// leaves the second when it lays out a covered citation, where the content of the
/// slide does not show it.
#let _covered-footnote-label = <touying-covered-footnote>
#let _covered-citation-label = <touying-covered-citation>

/// Where the last subslide of a slide begins and ends in the document. There is
/// one of each for every slide, so the nth of them belongs to the nth slide. A
/// label that carries the ordinal of the slide could not be put there, as the
/// ordinal is only known from the second layout pass on.
#let _last-subslide-start-marker = <touying-frozen-last-subslide-start>
#let _last-subslide-end-marker = <touying-frozen-last-subslide-end>

/// The marker in the dry run where the slide with this ordinal ends.
#let _build-dry-run-end-marker(ordinal) = label(
  "touying-frozen-dry-run-end-" + str(ordinal),
)

/// Where every page begins, at the start of its header, and ends, at the end of
/// its footer. Typst lays out the header of a page before its body and the
/// footer after it, so what they change lies outside the marks of the body.
#let _page-start-marker = <touying-frozen-page-start>
#let _page-end-marker = <touying-frozen-page-end>

/// Where content that is not part of a slide, like a speaker note, see
/// `_build-outside-slide`, and the dry run begin and end. What they hold is not
/// counted for a slide.
#let _outside-start-marker = <touying-frozen-outside-start>
#let _outside-end-marker = <touying-frozen-outside-end>
#let _dry-run-end-marker = <touying-dry-run-end>

/// Left at the start of the body of every page that starts a subslide, behind the
/// preamble of the slide, carrying the number of the subslide and whether it is
/// the first page of its slide. The next page finds out what this one has added
/// from it, and the header of a page tells from it whether the page continues a
/// subslide. In a handout the next page is the next one that is shown, which
/// need not be the next subslide.
#let _subslide-start-marker = <touying-frozen-subslide-start>

/// Where the page that `loc` lies on begins, at the start of its header, or
/// `loc` if there is no page mark before it.
///
/// Needs a `context`.
#let _get-page-start(loc) = {
  let count = counter(_page-start-marker).at(loc).first()
  if count == 0 { return loc }
  query(_page-start-marker).at(count - 1).location()
}

/// The starts of the subslides and the ends of the slides. The last of them
/// before a header tells whether its page starts a subslide.
#let _subslide-marks = selector(_subslide-start-marker).or(
  _last-subslide-end-marker,
)

/// What `target` selects between `start` and `end`, in the order of the document,
/// leaving out what a speaker note or the dry run holds, neither of which may
/// begin at `start`.
///
/// Needs a `context`.
#let _query-slide-content(target, start, end) = {
  let found = query(
    selector(target)
      .or(_outside-start-marker)
      .or(_outside-end-marker)
      .or(_dry-run-start-marker)
      .or(_dry-run-end-marker)
      .after(start)
      .before(end),
  )
  let is-outside = false
  let kept = ()
  for it in found {
    let label = it.at("label", default: none)
    if label in (_outside-start-marker, _dry-run-start-marker) {
      is-outside = true
    } else if label in (_outside-end-marker, _dry-run-end-marker) {
      is-outside = false
    } else if not is-outside {
      kept.push(it)
    }
  }
  kept
}

/// The parts of a slide that the headings and changes in `entries` of
/// `_get-document-map` are sorted into: its preamble, the subslides before the
/// last, the last subslide, and what follows the last subslide.
#let _part-preamble = 0
#let _part-earlier-subslides = 1
#let _part-last-subslide = 2
#let _part-behind = 3

/// Where every slide, its parts and its subslides are, from one walk through the
/// marks of the document. A query between two places for every slide or page
/// would be kept by Typst for each of them, which grows with the square of the
/// number of pages.
///
/// The result has `slides`, one record for every slide, by its position among the
/// marks of its kind. The functions that work on one slide are handed its record
/// and not the whole map: a call takes time in proportion to what it is handed.
/// A record has
/// - `page-start`: the start of its first page,
/// - `preamble`: from `start` to the end of its preamble, none if no subslide
///   follows it,
/// - `header`: from the start of the first page of the last subslide to the start
///   of its body,
/// - `pages`: how many pages the last subslide runs over, up to the first page of
///   the next slide, or up to its body if the dry run follows it, as Typst lays
///   the header and the footer out on every one of them,
/// - `last`: from the start of the body of the last subslide to its end, at the
///   end of the footer of its last page, or with its body if the dry run follows
///   it, which is the case for the last slide of the document.
///
/// `header`, `last` and `preamble` are none, and `pages` is 1, while the document
/// does not have the marks of every slide yet.
///
/// With `change-labels`, the result also has `entries`, for every slide its
/// headings and the changes with one of these labels, in the order of the
/// document, each with the part of the slide it is in, see `_part-last-subslide`.
/// A speaker note and the dry run have none.
///
/// Needs a `context`.
///
/// - change-labels (array, none): The labels of the changes to find, none to
///   find no `entries`.
///
/// -> dictionary
#let _get-document-map(change-labels: none) = {
  let slides = ()
  let last-subslides = ()
  let last-ends = ()
  let page-start = none
  // The first start of a slide or of a last subslide on the page.
  let first-body-mark = none
  let is-preamble-open = false
  let is-end-open = false
  let is-counting-pages = false
  let target = selector(_page-start-marker)
    .or(_page-end-marker)
    .or(_slide-ordinal-steps)
    .or(_subslide-start-marker)
    .or(_last-subslide-start-marker)
    .or(_last-subslide-end-marker)
    .or(_dry-run-start-marker)
  let is-finding-headings = change-labels != none
  if is-finding-headings {
    target = target.or(
      touying-select-real(selector.or(
        heading,
        _outside-start-marker,
        _outside-end-marker,
        ..change-labels,
      )),
    )
  }
  let entries = ()
  let part = _part-behind
  let is-outside = false
  for it in query(target) {
    let label = it.at("label", default: none)
    if is-finding-headings {
      if label in (_outside-start-marker, _outside-end-marker) {
        is-outside = label == _outside-start-marker
        continue
      } else if it.func() == heading or label in change-labels {
        if not is-outside and part != _part-behind {
          entries
            .at(-1)
            .push(if it.func() == heading {
              (part: part, heading: it)
            } else {
              (part: part, label: label)
            })
        }
        continue
      }
    }
    let here = it.location()
    let page-or-here = if page-start == none { here } else { page-start }
    if label == _page-start-marker {
      page-start = here
      first-body-mark = none
      if is-counting-pages { last-subslides.at(-1).pages += 1 }
    } else if label == _page-end-marker {
      // A page that only holds what spills over, like a footnote, has no body.
      if is-end-open { last-ends.at(-1) = here }
    } else if label == _dry-run-start-marker {
      is-end-open = false
      is-counting-pages = false
    } else if label == none {
      part = _part-preamble
      if first-body-mark == none { first-body-mark = here }
      // The page of the slide has started before its mark, so it is not a page
      // of the slide before.
      if is-counting-pages { last-subslides.at(-1).pages -= 1 }
      is-end-open = false
      is-counting-pages = false
      slides.push((
        start: here,
        page-start: page-or-here,
        preamble-end: none,
      ))
      if is-finding-headings { entries.push(()) }
      is-preamble-open = true
    } else if label == _subslide-start-marker {
      if part == _part-preamble { part = _part-earlier-subslides }
      if is-preamble-open { slides.at(-1).preamble-end = here }
      is-preamble-open = false
    } else if label == _last-subslide-start-marker {
      if part != _part-behind { part = _part-last-subslide }
      if first-body-mark == none or page-start == none {
        first-body-mark = here
      }
      is-preamble-open = false
      last-subslides.push((
        start: here,
        header: (start: page-or-here, end: first-body-mark),
        pages: 1,
      ))
      is-counting-pages = true
    } else {
      if part == _part-last-subslide { part = _part-behind }
      last-ends.push(here)
      is-end-open = true
    }
  }
  let is-complete = last-subslides.len() == last-ends.len()
  let records = slides
    .enumerate()
    .map(((position, slide)) => {
      let has-last = is-complete and position < last-subslides.len()
      (
        page-start: slide.page-start,
        preamble: if has-last and slide.preamble-end != none {
          (start: slide.start, end: slide.preamble-end)
        },
        header: if has-last { last-subslides.at(position).header },
        pages: if has-last { last-subslides.at(position).pages } else { 1 },
        last: if has-last {
          (
            start: last-subslides.at(position).start,
            end: last-ends.at(position),
          )
        },
      )
    })
  (slides: records, entries: entries)
}

/// The record of a slide that the document has no marks of, see
/// `_get-document-map`.
#let _missing-slide-record = (
  page-start: none,
  preamble: none,
  header: none,
  pages: 1,
  last: none,
)

/// Whether an item is one of Theorion's counters, which are dictionaries of
/// functions.
#let _is-theorion-counter(item) = (
  type(item) == dictionary and "get-inherited-levels" in item
)

/// The value of `item` at `loc`, as of the previous layout pass.
///
/// Needs a `context`.
#let _read-at(item, loc) = if type(item) == dictionary {
  (item.at)(selector(loc))
} else {
  item.at(selector(loc))
}

/// The value of `item` at `loc` for a recalled slide to set it to. A Theorion
/// counter that inherits the levels of the headings leaves out the zero of a
/// heading that has no number yet when it is read, and setting it takes the levels
/// it inherits off the front, so the number would be lost.
///
/// Needs a `context`.
#let _read-for-recall(item, loc) = {
  let value = _read-at(item, loc)
  if not _is-theorion-counter(item) { return value }
  (0,) * calc.max(0, (item.get-inherited-levels)(loc) + 1 - value.len()) + value
}

/// The states that a slide only adds entries to. They are not rewound to a value
/// but have the entries of the previous subslide taken off, see
/// `_build-rewind`: a value would have to come from the dry run, and the
/// entries of ctheorems carry a number from a `context`, which the dry run
/// cannot repeat in the layout passes that Typst makes.
#let _append-only-keys = ("thm-stored",)

/// Whether an item is one of the states that a slide only adds entries to.
#let _is-append-only(item) = (
  type(item) == state and item.update(0).key in _append-only-keys
)

/// Sets `item` to `value`. A state is set through a function, so that a value
/// which is itself a function is stored and not called.
#let _set-item(item, value) = {
  if _is-theorion-counter(item) {
    (item.update)(value)
  } else if type(item) == state {
    item.update(_ => value)
  } else {
    item.update(value)
  }
}

/// Whether a slide shows pages of a slide that is already in the document. It
/// changes the items again, but it has no subslides of its own to rewind.
///
/// - self (dictionary): The presentation context.
///
/// -> bool
#let _is-recalled(self) = "_recall-subslide" in self

/// Whether the subslides of a slide start from the values the slide started
/// with.
///
/// - self (dictionary): The presentation context.
///
/// -> bool
#let _is-freezing(self) = (
  not _is-recalled(self)
    and self.at("enable-frozen-states-and-counters", default: true)
)

/// The frozen items of a slide, whether it freezes them or not.
///
/// - self (dictionary): The presentation context.
///
/// -> array
#let _list-frozen-items(self) = {
  let items = (
    self.frozen-states
      + self.default-frozen-states
      + self.frozen-counters
      + self.default-frozen-counters
  ).dedup()
  for item in items {
    if type(item) not in (counter, state) and not _is-theorion-counter(item) {
      panic(
        "frozen-states and frozen-counters take Typst counters and states, and Theorion's counters. Got "
          + repr(item),
      )
    }
  }
  items
}

/// The items frozen on a slide, each of them once. Where nothing is frozen, none.
///
/// - self (dictionary): The presentation context.
///
/// -> array
#let _get-frozen-items(self) = {
  if not _is-freezing(self) { return () }
  _list-frozen-items(self)
}

/// Whether a counter counts elements: equations, figures, footnotes or headings.
/// A `context` can make such elements without the content of the slide showing
/// them, and a show rule can change their numbering, but the document has them.
///
/// - item (any): A frozen item.
///
/// -> bool
#let _is-element-counter(item) = {
  if type(item) != counter { return false }
  type(item.update(0).key) == selector
}

/// Whether a counter is the one of headings.
///
/// - item (any): A frozen item.
///
/// -> bool
#let _is-heading-counter(item) = (
  type(item) == counter and item.update(0).key == selector(heading)
)

/// The labels of the content `it` is made of.
#let _get-labels(it) = {
  if type(it) != content { return () }
  let own = if it.has("label") { (it.label,) } else { () }
  own + tree.children-of(it).map(_get-labels).flatten()
}

/// How the changes to `items` can be told from any other element: by the key of
/// the counter or state they change (a selector for a counter of an element),
/// and for Theorion's counters, which are not Typst counters, by the labels of
/// the metadata they leave.
///
/// The elements of the counters in `from-document` do not step their counter in
/// the result: their steps come from the document, see `_plan-last-subslide-replay`.
/// The changes that the content makes to the counters in `collected` are not in
/// the result either, but handed back by `_filter-content`, as the document says
/// where they stand among the elements of the counter.
///
/// - items (array): The frozen items.
/// - from-document (array): Counters whose elements are counted in the document.
/// - collected (array): Counters whose changes are handed back.
/// - announced (array): The announcements of the slide, see `_get-announcements`.
/// - keep-headings (bool): Whether a heading stays in the dry run, see
///   `_build-heading-update`.
/// - counts-headings (bool): Whether a heading steps its counter from the
///   content, where the document does not hold the heading, see
///   `_build-heading-step`.
/// - environments (dictionary, none): Where the document does not hold an
///   environment of ctheorems 2.x, the `entries` that the environments of the
///   document stored, by supplement, and the levels of the `heading` counter that the
///   environments of the slide start from, see `_build-theorem-environment-2x`.
///
/// The result also has `heading-copies`, see `_build-heading-marks`.
///
/// -> dictionary
#let _get-update-marks(
  items,
  from-document: (),
  collected: (),
  announced: (),
  keep-headings: false,
  counts-headings: false,
  environments: none,
) = {
  let keys = ()
  let step-keys = ()
  let collected-keys = ()
  let labels = ()
  // Theorion's counters leave labelled metadata, all others a keyed update.
  for item in items {
    if _is-theorion-counter(item) {
      labels += _get-labels((item.step)()) + _get-labels((item.update)((0,)))
    } else {
      let key = item.update(0).key
      keys.push(key)
      if item in collected { collected-keys.push(key) }
      if item not in from-document and item not in collected {
        step-keys.push(key)
      }
    }
  }
  (
    keys: keys,
    step-keys: step-keys,
    collected-keys: collected-keys,
    labels: labels,
    announced: announced,
    keep-headings: keep-headings,
    counts-headings: counts-headings,
    environments: environments,
    heading-copies: none,
  )
}

/// Whether `it` is a change of one of the items that `marks` describes. Touying
/// and other packages keep states and metadata of their own, which the dry run
/// must not repeat.
#let _is-update-of(it, marks) = {
  if tree.is-update(it) {
    it.key in marks.keys
  } else {
    it.func() == metadata and it.at("label", default: none) in marks.labels
  }
}

/// The label of the metadata that Theorion leaves in every environment.
#let _theorion-frame-label = <theorion-frame-metadata>

/// Whether `it` is the metadata that Theorion leaves in the body of an
/// environment, which holds the body as it was written.
#let _is-theorion-frame(it) = (
  tree.is-metadata(it)
    and it.at("label", default: none) == _theorion-frame-label
    and type(it.value) == dictionary
    and "body" in it.value
)

/// The first image, table or raw element in `it`, which is what Typst takes the
/// kind of a figure from, anywhere in its body.
#let _find-first-figure-kind(it) = {
  if type(it) == array {
    for piece in it {
      let found = _find-first-figure-kind(piece)
      if found != none { return found }
    }
    return none
  }
  if type(it) != content { return none }
  if it.func() in (image, table, raw) { return it.func() }
  _find-first-figure-kind(tree.children-of(it))
}

/// The counter of the kind a figure has. A figure without a kind takes it from
/// the first image, table or raw element in its body, and is an image figure if
/// there is none.
#let _get-figure-counter-key(it) = {
  let kind = it.at("kind", default: auto)
  if kind == auto {
    kind = _find-first-figure-kind(it.body)
    if kind == none { kind = image }
  }
  figure.where(kind: kind)
}

/// Whether an element of the kind `func` is numbered. A numbering that is not
/// given on the element is the one in force where the element is.
///
/// Needs a `context`.
///
/// - element-numbering (auto, none, str, function): The numbering of the element.
/// - func (function): The element function.
///
/// -> bool
#let _is-numbered(element-numbering, func) = {
  let numbering = if element-numbering == auto {
    func.numbering
  } else {
    element-numbering
  }
  numbering != none
}

/// The step of the counter `counter-key` that an element of the kind `func`
/// makes, if it is numbered.
#let _build-step-if-numbered(counter-key, element-numbering, func) = context {
  if _is-numbered(element-numbering, func) { counter(counter-key).step() }
}

/// Steps the heading counter at the level the heading has, as the show rule
/// would. Built from the content, so set rules around the heading apply.
///
/// - it (content): The heading.
///
/// -> content
#let _build-heading-step(it) = context {
  let numbering = it.at("numbering", default: auto)
  if numbering == auto { numbering = heading.numbering }
  if numbering == none { return }
  let level = it.at("level", default: auto)
  if level == auto {
    level = (
      it.at("offset", default: heading.offset) + it.at("depth", default: 1)
    )
  }
  counter(heading).step(level: level)
}

/// The copy of a heading that stays in the dry run for Theorion, which works its
/// numbers out from the headings before it. It is out of every outline, and its
/// title is not laid out, so it counts nothing a second time.
///
/// - it (content): A heading, from the content of a slide or queried.
///
/// -> content
#let _build-heading-copy(it) = {
  let fields = it.fields()
  let _ = fields.remove("label", default: none)
  let _ = fields.remove("body", default: none)
  show heading: none
  heading(..fields, outlined: false, bookmarked: false, it.body)
}

/// What a heading of the content of a slide does to the frozen counters: a copy
/// for Theorion, a step of its counter if the document does not hold the heading,
/// nothing otherwise.
///
/// - marks (dictionary): See `_get-update-marks`.
/// - it (content): The heading.
///
/// -> content, none
#let _build-heading-update(marks, it) = {
  if selector(heading) not in marks.step-keys { return none }
  if marks.keep-headings { return _build-heading-copy(it) }
  if marks.counts-headings { _build-heading-step(it) }
}

/// The copies of the headings of the document in the preamble of a slide, if the
/// dry run keeps headings for the counter of headings.
///
/// - marks (dictionary): See `_get-update-marks`.
/// - entries (array): The `entries` of the slide, see `_get-document-map`.
///
/// -> content
#let _build-preamble-heading-copies(marks, entries) = {
  if selector(heading) not in marks.step-keys { return none }
  entries
    .filter(entry => entry.part == _part-preamble and "heading" in entry)
    .map(entry => _build-heading-copy(entry.heading))
    .sum(default: none)
}

/// The `marks` that place the headings of the document in these parts of the
/// slide among the changes of the content, instead of copying the headings of the
/// content.
///
/// - marks (dictionary): See `_get-update-marks`.
/// - entries (array): The `entries` of the slide, see `_get-document-map`.
/// - parts (array): The parts of the slide that the content holds, see
///   `_part-last-subslide`.
///
/// -> dictionary
#let _build-heading-marks(marks, entries, parts) = {
  if selector(heading) not in marks.step-keys { return marks }
  // The copies of the headings in front of the first change, of the second, and
  // so on, and behind the last.
  let copies = (none,)
  for entry in entries.filter(entry => entry.part in parts) {
    if "heading" in entry {
      copies.at(-1) += _build-heading-copy(entry.heading)
    } else if entry.label in marks.labels {
      copies.push(none)
    }
  }
  let has-copies = copies.any(copy => copy != none)
  marks + (keep-headings: false, heading-copies: if has-copies { copies })
}

/// The key of the counter that an element counts in, for the elements that a
/// document counts: a footnote that is not a reference to another one, a block
/// equation, a figure and a heading. None for anything else.
///
/// - it (content): A piece of content.
///
/// -> selector, none
#let _find-counting-key(it) = {
  if it.func() == footnote and type(it.body) != label {
    selector(footnote)
  } else if it.func() == math.equation and it.at("block", default: false) {
    selector(math.equation)
  } else if it.func() == figure {
    _get-figure-counter-key(it)
  } else if it.func() == heading {
    selector(heading)
  }
}

/// The step that an element makes of the counter it counts in, if that counter
/// is frozen and its steps are not taken from the document.
///
/// - marks (dictionary): See `_get-update-marks`.
/// - it (content): The element.
///
/// -> content, none
#let _build-counting-step(marks, it) = {
  if it.func() == heading { return _build-heading-update(marks, it) }
  let key = _find-counting-key(it)
  if key == none or key not in marks.step-keys { return none }
  // A footnote is counted whatever its numbering is.
  if it.func() == footnote { return counter(footnote).step() }
  _build-step-if-numbered(key, it.at("numbering", default: auto), it.func())
}

// -------------------------------------
//   ctheorems
// -------------------------------------
//
// ctheorems keeps its numbers in states that it changes inside `context`s, which
// the dry run cannot look into. The figure that an environment makes does not say
// what the closures in them do: it holds only the supplement and the numbering,
// not the counter, its base and the base level. So the dry run gets the changes
// in two ways, one for each major version.

/// The states of ctheorems 2.x.
#let _theorem-counters = state("thm-counters", (:))
#let _theorem-store = state("thm-stored", ())

/// The environments of ctheorems 2.x that the real last subslide of the slide
/// has, whatever made them, each with what a repeat of its
/// change to `thm-counters` needs: the entry that it stored, which holds the
/// counter, its base and the base level, and the levels of the heading counter
/// where it is. Both are read at the metadata that the environment leaves, in
/// the real document, so they are there from the second layout pass on and do
/// not wait for the dry run.
///
/// Needs a `context`.
///
/// - slide-map (dictionary): The record of the slide, see `_get-document-map`.
///
/// -> array
#let _get-theorem-environments(slide-map) = {
  let last-subslide = slide-map.last
  if last-subslide == none { return () }
  query(
    selector(<meta:thm-env-counter>)
      .after(last-subslide.start)
      .before(last-subslide.end),
  )
    .map(found => (
      stored: _theorem-store.at(found.location()),
      heading: counter(heading).at(found.location()),
    ))
    // Nothing is stored yet in the first layout pass.
    .filter(found => found.stored.len() > 0)
    .map(found => (entry: found.stored.last(), heading: found.heading))
}

/// The change that `thm-counter-step` of ctheorems 2.x makes to `thm-counters`
/// for an environment: the copy of the heading counter, and the count of its own
/// counter, which starts again where its base has moved on.
///
/// - entry (dictionary): What `thm-stored` holds for the environment.
/// - heading (array): The levels of the heading counter where it is.
///
/// -> function
#let _build-theorem-counter-step(entry, heading) = {
  let (counter: name, base: base, base-level: base-level) = entry
  counters => {
    counters.insert("heading", heading)
    if name not in counters { counters.insert(name, (0,)) }
    let own = counters.at(name)
    if base == none {
      counters.at(name) = (own.last() + 1,)
      return counters
    }
    let parent = counters.at(base)
    if base-level != none and parent.len() < base-level {
      parent += (0,) * (base-level - parent.len())
    } else if base-level != none {
      parent = parent.slice(0, base-level)
    }
    counters.at(name) = if own.slice(0, -1) == parent {
      (..parent, own.last() + 1)
    } else {
      (..parent, 1)
    }
    counters
  }
}

/// The step that an environment of ctheorems 2.x makes of `thm-counters`, none
/// if it has no numbering.
///
/// - entry (dictionary): What `thm-stored` holds for the environment.
/// - heading (array): The levels of the heading counter where it is.
///
/// -> content, none
#let _build-theorem-environment-step(entry, heading) = {
  if entry.numbering != none {
    _theorem-counters.update(_build-theorem-counter-step(entry, heading))
  }
}

/// What the environments of ctheorems 2.x in the last subslide of a slide do to
/// `thm-counters`, again and in the order they were made. An environment with
/// `numbering: none` does not step its counter. One with a `number:` of its own
/// does not either, but cannot be told from the others, so it is stepped.
///
/// The entries in `thm-stored` are not replayed. Each carries the number as it
/// reads the counter in a `context`, and a replay that reads `thm-counters` too
/// needs more layout passes than Typst makes. They are not rewound to a value
/// either, see `_build-rewind`.
///
/// Needs a `context`.
///
/// - marks (dictionary): See `_get-update-marks`.
/// - slide-map (dictionary): The record of the slide, see `_get-document-map`.
///
/// -> content
#let _build-theorem-environment-steps(marks, slide-map) = {
  if "thm-counters" not in marks.keys { return none }
  for environment in _get-theorem-environments(slide-map) {
    _build-theorem-environment-step(environment.entry, environment.heading)
  }
}

/// The figure of an environment of ctheorems 1.x, deprecated, see
/// `_default-frozen-states` in `src/configs.typ`. The version 1.x stores no entry
/// of an environment and its metadata has only the identifier, so the
/// `context` that changes `thm` is kept as it is in the dry run. It changes a
/// state and makes no content, so it has no label that a reference could find
/// twice.
///
/// - marks (dictionary): See `_get-update-marks`.
/// - it (content): A piece of content.
///
/// -> bool
#let _is-theorem-environment-1x(marks, it) = (
  it.func() == figure
    and it.at("kind", default: none) == "thmenv"
    and "thm" in marks.keys
)

/// The contexts in the figure of an environment of ctheorems 1.x that change
/// `thm`: the ones in front of the metadata that it leaves. Formatting follows
/// the metadata, and may hold labels.
#let _get-theorem-contexts-1x(it) = {
  if not tree.is-sequence(it.body) { return () }
  let before = ()
  for child in it.body.children {
    if child.at("label", default: none) == <meta:thmenvcounter> { break }
    if child.func() == tree.typst-builtin-context { before.push(child) }
  }
  before
}

/// Whether `it` changes `thm-qed-done`. Only the start of a proof does so in
/// plain view, with a reset. The end of it sets the state in a `context`.
#let _contains-qed-reset(it) = {
  if type(it) != content { return false }
  if tree.is-update(it) {
    it.key == "thm-qed-done"
  } else {
    tree.children-of(it).any(_contains-qed-reset)
  }
}

/// What a figure of ctheorems 1.x does to its states, around its content: the
/// `context` that steps the counter in front, and in a proof the set of
/// `thm-qed-done` to true behind.
///
/// - marks (dictionary): See `_get-update-marks`.
/// - it (content): A piece of content.
///
/// -> array
#let _build-theorem-environment-1x(marks, it) = {
  if not _is-theorem-environment-1x(marks, it) { return (none, none) }
  let ends-proof = "thm-qed-done" in marks.keys and _contains-qed-reset(it)
  (
    _get-theorem-contexts-1x(it).sum(default: none),
    if ends-proof { state("thm-qed-done", ()).update(true) },
  )
}

/// The step of `thm-counters` that a figure of ctheorems 2.x makes, taken from the
/// entry stored for its supplement, where the document does not hold the figure,
/// see `_get-update-marks`.
///
/// - marks (dictionary): See `_get-update-marks`.
/// - it (content): A piece of content.
///
/// -> content, none
#let _build-theorem-environment-2x(marks, it) = {
  if (
    it.func() != figure
      or it.at("kind", default: none) != "thm-env"
      or marks.environments == none
  ) { return none }
  let entry = marks.environments.entries.at(repr(it.supplement), default: none)
  if entry != none {
    _build-theorem-environment-step(entry, marks.environments.heading)
  }
}

/// The kind of the mark that `touying-notify-contextual-update` leaves.
#let _contextual-update-kind = tree.passed-on-mark-kinds.contextual-update

/// Left by every announcement, so that the real document can be asked for them.
#let _announcement-label = <touying-frozen-announcement>

/// The kind of the mark that carries the place of an announcement into its
/// closure, in the dry run.
#let _here-kind = tree.passed-on-mark-kinds.here

/// Whether `it` is a `context`, or holds one.
///
/// - it (any): A piece of content.
///
/// -> bool
#let _contains-context(it) = {
  if type(it) != content { return false }
  if it.func() == tree.typst-builtin-context { return true }
  tree.children-of(it).any(_contains-context)
}

/// The texts in the `repr` of a piece of content that tell it holds a change of a
/// counter or a state, or a metadata, which Theorion's counters leave.
#let _update-needles = (
  tree.typst-builtin-counter-update,
  tree.typst-builtin-state-update,
  metadata,
).map(func => repr(func) + "(")

/// What in `it` can change a frozen item where its content shows it: in
/// `updated`, the keys of the counters and states it updates, the labels of its
/// metadata, which Theorion's counters leave, and `auto` for an announced change,
/// which can be of any item, and in `counted`, the keys of the counters that its
/// elements count in. What a `context` makes is not seen.
///
/// With `is-updates-only` it gives no `counted`, and it looks at the text that
/// `repr` makes of `it` before it walks, and does not walk what has no change in
/// it. The text shows every piece of content that the walk reaches, so a change
/// cannot be missed.
///
/// - it (content, array): Content, or pieces of it.
/// - is-updates-only (bool): Whether only `updated` is wanted.
///
/// -> dictionary
#let _get-changes(it, is-updates-only: false) = {
  if is-updates-only {
    let shown = repr(it)
    if not _update-needles.any(needle => shown.contains(needle)) {
      return (updated: (), counted: ())
    }
  }
  // One loop without a call for every piece, as Typst keeps the result of
  // every call, which costs more than the walk.
  let updates = (
    tree.typst-builtin-counter-update,
    tree.typst-builtin-state-update,
  )
  let pending = (it,)
  let updated = ()
  let counted = ()
  while pending.len() > 0 {
    let node = pending.pop()
    if type(node) == array {
      pending += node
      continue
    }
    if type(node) != content { continue }
    let func = node.func()
    if func in updates {
      updated.push(node.key)
      continue
    }
    if func == metadata {
      if node.has("label") { updated.push(node.label) }
      let value = node.value
      if type(value) == dictionary {
        if value.at("kind", default: none) == _contextual-update-kind {
          updated.push(auto)
        } else if (
          "body" in value
            and node.at("label", default: none) == _theorion-frame-label
        ) {
          pending.push(value.body)
        }
      }
      continue
    }
    if not is-updates-only {
      if func == footnote {
        if type(node.body) != label { counted.push(selector(footnote)) }
      } else if func == math.equation {
        if node.at("block", default: false) {
          counted.push(selector(math.equation))
        }
      } else if func == heading {
        counted.push(selector(heading))
      } else if func == figure {
        counted.push(_get-figure-counter-key(node))
      }
    }
    for value in node.fields().values() {
      if type(value) in (content, array) { pending.push(value) }
    }
  }
  (updated: updated.dedup(), counted: counted.dedup())
}

/// What the page and the content of a subslide change where their content shows
/// it, for the rewind of the next subslide, see `_get-changes`. The content is
/// looked at apart from the page, as most of it makes no change and the page,
/// with its marks, always does.
///
/// - page-parts (array): The header, the preambles and the footer of the page.
/// - body (content): The content of the subslide.
///
/// -> dictionary
#let _get-subslide-changes(page-parts, body) = {
  let in-page = _get-changes(page-parts, is-updates-only: true)
  let in-body = _get-changes(body, is-updates-only: true)
  (updated: (in-page.updated + in-body.updated).dedup())
}

/// Tells touying about a change to a frozen counter or state that needs a
/// `context`, which touying cannot look into. There are two forms.
///
/// With a closure,
/// `touying-notify-contextual-update(() => c.update(query(selector(<entry>).before(touying-here())).len()))`,
/// the closure is the change and nothing else: it runs in a `context` of its own
/// in the slide and again in the dry run, which drops anything it returns besides
/// the changes. It takes no argument and queries what it needs. Any change, a set
/// to a number or `n => n * 2`, is replayed as the closure gives it.
///
/// With content and a mirror, `touying-notify-contextual-update(content, mirror: () => ..)`,
/// the content is what the slide shows and does, and it makes the change itself in
/// a `context`, of a package that you cannot change or of your own that also shows
/// something. A content without a `context` is an error, as nothing in it is
/// hidden from touying. The mirror is a closure like the one above that gives the change the
/// content makes, and only the dry run runs it. What the content shows of its own,
/// like a step or an update, is replayed besides, so the mirror gives only what is
/// hidden in a `context`.
///
/// The dry run lies at the end of the document, so a query of elements before the
/// closure, like `query(selector(heading).before(here()))`, sees too much there.
/// Use `touying-here()` for the place instead, or read counters and states, which
/// the dry run sets to the values of the slide. A closure that reads the item it
/// changes, like `() => c.update(c.get() + 1)`, depends on the slides before it.
/// Use `c.update(n => n + 1)` instead.
///
/// An announcement inside a `context` of your own is not seen, as touying only
/// finds what the content of the slide shows.
///
/// - content (function, content): The closure, or the content that makes the
///   change.
/// - mirror (function, none): With content, the closure that gives its change.
///
/// -> content
#let touying-notify-contextual-update(content, mirror: none) = {
  let closure = if type(content) == function { content } else { mirror }
  assert(
    type(closure) == function and (type(content) != function or mirror == none),
    message: "touying-notify-contextual-update takes a closure, or content and a `mirror:` closure.",
  )
  assert(
    type(content) == function or _contains-context(content),
    message: "the content of touying-notify-contextual-update has no `context` so nothing is hidden from touying. write it as plain content instead.",
  )
  [#metadata((
      kind: _contextual-update-kind,
      closure: closure,
    ))#_announcement-label]
  if type(content) == function { context content() } else { content }
}

/// The place that a closure announced with `touying-notify-contextual-update`
/// reads from. In the slide it is `here()`. In the dry run, which lies at the end
/// of the document, it is the place of the announcement in the slide, so a query
/// like `query(selector(heading).before(touying-here()))` finds the same in both.
///
/// Needs a `context`.
///
/// -> location
#let touying-here() = {
  // A marker of one item is read back as that item, not as an array.
  let carried = list.marker
  if type(carried) == content and tree.is-kind(carried, _here-kind) {
    carried.value.location
  } else {
    here()
  }
}

/// Where `_filter-content` keeps how many announcements it has met, as the nth one
/// in the content is the nth one in the document.
#let _announcements-met-key = "announcements-met"

/// Where `_filter-content` keeps how many changes it has met that have the copies
/// of the headings of the document in front of them, see `_build-heading-marks`.
#let _changes-met-key = "changes-met"

/// Whether `it` holds anything that `_filter-content` keeps or hands back for
/// `marks`. Most content holds none of it, and a walk without a call for every
/// piece costs much less than the filter.
///
/// - marks (dictionary): See `_get-update-marks`.
/// - it (any): Content, or pieces of it.
///
/// -> bool
#let _contains-item-change(marks, it) = {
  let changes = _get-changes(it)
  let counted = marks.step-keys
  if "thm" in marks.keys { counted.push(figure.where(kind: "thmenv")) }
  if marks.environments != none { counted.push(figure.where(kind: "thm-env")) }
  (
    changes.updated.any(key => key in marks.keys + marks.labels + (auto,))
      or changes.counted.any(key => key in counted)
  )
}

/// The pieces of a sequence in the order that Typst realizes them in: the
/// changes that stand between the items of a list, an enumeration or a term
/// list are moved behind its last item, as Typst moves any tag out of the list
/// it would otherwise split. Spaces and paragraph breaks between the items stay
/// with them.
///
/// - pieces (array): The children of a sequence.
///
/// -> array
#let _move-changes-behind-list-items(pieces) = {
  let item-funcs = (list.item, enum.item, terms.item)
  let result = ()
  let run = none
  let waiting = ()
  for piece in pieces {
    let func = if type(piece) == content { piece.func() }
    if func in item-funcs and (run == none or func == run) {
      run = func
      result.push(piece)
    } else if (
      run != none
        and func != none
        and (func == metadata or tree.is-update(piece))
    ) {
      waiting.push(piece)
    } else if run != none and func in (tree.typst-builtin-space, parbreak) {
      result.push(piece)
    } else {
      result += waiting
      waiting = ()
      run = if func in item-funcs { func }
      result.push(piece)
    }
  }
  result + waiting
}

/// The filter of `_filter-to-item-updates`, with the changes met so far to the
/// counters that `marks` hands back, by the representation of their key. Returns
/// the kept content and the changes met.
#let _filter-content(marks, it, collected) = {
  // Several pieces of content, in their order.
  if type(it) == array {
    let kept = none
    for piece in _move-changes-behind-list-items(it) {
      let (part, met) = _filter-content(marks, piece, collected)
      collected = met
      kept = kept + part
    }
    return (kept, collected)
  }
  if type(it) != content { return (none, collected) }
  // An announced change is called again here, in a `context` of its own. What it
  // returns is kept as it is.
  if tree.is-kind(it, _contextual-update-kind) {
    let inner-marks = marks + (collected-keys: (), heading-copies: none)
    let call = context {
      _filter-content(inner-marks, (it.value.closure)(), (:)).first()
    }
    let index = collected.at(_announcements-met-key, default: 0)
    collected.insert(_announcements-met-key, index + 1)
    let place = marks.announced.at(index, default: none)
    return (
      if place == none { call } else {
        let carrier = [#metadata((kind: _here-kind, location: place.location))]
        {
          set list(marker: carrier)
          call
        }
      },
      collected,
    )
  }
  // Theorion hands the body of an environment to a render function that runs in
  // a `context`, so the body is not in the tree. What it changes, a lemma in a
  // theorem or an update of a counter, is found in the copy that the metadata of
  // the environment holds, which is the body once.
  if _is-theorion-frame(it) {
    return _filter-content(marks, it.value.body, collected)
  }
  // A change of an item stays as it is, or is handed back.
  if _is-update-of(it, marks) {
    if tree.is-update(it) and it.key in marks.collected-keys {
      let name = repr(it.key)
      collected.insert(name, collected.at(name, default: ()) + (it,))
      return (none, collected)
    }
    if it.func() == metadata and marks.heading-copies != none {
      let met = collected.at(_changes-met-key, default: 0)
      collected.insert(_changes-met-key, met + 1)
      return (marks.heading-copies.at(met, default: none) + it, collected)
    }
    return (it, collected)
  }
  // An element that counts steps the counter without being an element, and
  // what is inside it is kept.
  let (inner, met) = _filter-content(marks, tree.children-of(it), collected)
  let kept = _build-counting-step(marks, it) + inner
  let (before, after) = _build-theorem-environment-1x(marks, it)
  kept = before + _build-theorem-environment-2x(marks, it) + kept + after
  // A style can change whether the kept elements count, so it stays around them.
  if kept != none and tree.shape-of(it) == "styled" {
    kept = tree.reconstruct-styled(it, kept)
  }
  (kept, met)
}

/// What of the content of a slide changes one of the items that `marks`
/// describes, and nothing else, in the order the slide does it.
///
/// - marks (dictionary): See `_get-update-marks`.
/// - it (any): The content of a slide.
///
/// -> content, none
#let _filter-to-item-updates(marks, it) = {
  if marks.heading-copies != none {
    let (kept, collected) = _filter-content(marks, it, (:))
    let met = collected.at(_changes-met-key, default: 0)
    (
      kept
        + marks
          .heading-copies
          .slice(calc.min(met, marks.heading-copies.len()))
          .sum(default: none)
    )
  } else if _contains-item-change(marks, it) {
    _filter-content(marks, it, (:)).first()
  }
}

/// Whether one of the Theorion counters in `items` takes levels from the
/// headings where the slide starts. Its numbers are worked out from the headings
/// before it, which are in the dry run then. A counter with no levels has numbers
/// of its own.
///
/// Needs a `context`.
#let _is-taking-heading-levels(items, slide-start) = items.any(item => (
  _is-theorion-counter(item) and (item.get-inherited-levels)(slide-start) != 0
))

/// Marks where a slide starts, for the dry run. The dry run asks for the slide
/// by calling `build-dry-run`, only once there is a slide that needs it, so a
/// deck without animation never builds it.
///
/// - items (array): The frozen items of the slide.
/// - is-animated (bool): Whether the slide has more than one subslide, or a
///   handout does not show all of them, so that it needs the dry run.
/// - starts-dry-run (bool): Whether the dry run starts here if there is one. A
///   handout starts it at its first slide.
/// - build-dry-run (function): `(ordinal, items, keep-headings, is-last,
///   slide-map, headings) => content`, the slide as the dry run lays it out.
///   `items` are those of all slides in the dry run, which it keeps the changes
///   to. `keep-headings` says whether a heading stays in it, see
///   `_build-heading-update`. `is-last` says whether it is the last slide, whose
///   footer follows the dry run. `slide-map` is the record of the slide in the
///   marks of the document, see `_get-document-map`. `headings` are the
///   `entries` of the slide, see `_get-document-map`, none if it keeps no
///   heading or the document does not have the slide yet. It ends the preamble
///   of the slide with `_mark-dry-run-slide-start`.
/// - names (array): The names that the slide can be recalled by.
/// - recall-of (str, none): The name that the slide is recalled by, if it is a
///   copy. A copy needs the dry run, from the slide it copies on.
///
/// -> content
#let _mark-slide-start(
  items,
  is-animated,
  starts-dry-run,
  build-dry-run,
  names: (),
  recall-of: none,
) = {
  _slide-ordinal.step()
  // The dry run is laid out at the end of the document, where other numbering
  // can be in force than at the slide, after a set rule between two slides. The
  // marker carries the numbering, as a closure made around the dry run for every
  // slide costs time.
  context {
    [#metadata((
        items: items,
        is-animated: is-animated,
        starts-dry-run: starts-dry-run,
        build-dry-run: build-dry-run,
        numbering: (
          heading: heading.numbering,
          equation: math.equation.numbering,
          figure: figure.numbering,
        ),
        names: names,
        recall-of: recall-of,
      ))#_slide-start-marker]
  }
}

/// Marks where the body of a subslide starts, behind the preamble of the slide.
///
/// - subslide (int): The number of the subslide.
/// - is-first (bool): Whether it is the first page of its slide, the one with
///   the preamble. In a handout that is the first subslide that is shown.
///
/// -> content
#let _mark-subslide-start(subslide, is-first) = {
  [#metadata((subslide: subslide, is-first: is-first))#_subslide-start-marker]
}

/// Marks where the body of the last subslide of a slide begins or ends in the
/// document, so that the dry run can ask the document what the subslide made and
/// announced, the check can read the values it ends with, and the header of the
/// next page can tell that the slide has ended.
///
/// - position (str): `"start"` or `"end"`.
///
/// -> content
#let _mark-last-subslide(position) = {
  let marker = if position == "start" {
    _last-subslide-start-marker
  } else {
    _last-subslide-end-marker
  }
  [#metadata(none)#marker]
}

/// Whether a queried element is one that a counter can count: a footnote that is
/// not a reference to another one, a block equation, a figure or a heading.
#let _is-countable(it) = _find-counting-key(it) != none

/// Whether a queried element has been counted by its counter.
#let _is-counted(it) = {
  if it.func() in (math.equation, figure, heading) {
    it.at("numbering", default: none) != none
  } else {
    true
  }
}

/// The stack that Theorion pushes the QED symbol of a proof onto where the body
/// starts, and pops where it ends.
#let _theorion-qed-stack = state("theorion-qed-stack", ())

/// Whether the change at `position` of the queried `found` is the one that a
/// Theorion environment with a QED symbol, like `proof`, makes behind the block
/// equation that ends its body. That equation is numbered with the symbol, so it
/// steps the equation counter, and `counter(math.equation).update(i => i - 1)`
/// takes the step back. Both are made in a `context`, so the content of the slide
/// does not show them.
///
/// It is told by where it stands, not by the equation: right before the pop of
/// the symbol, the next update of the stack, which leaves the stack shorter. A
/// change of the slide in front of a proof stands before the push, which makes
/// it longer.
///
/// Needs a `context`.
///
/// - found (array): Changes of the equation counter, block equations and updates
///   of the stack, in the order of the document.
/// - position (int): The position of a change of the equation counter in it.
///
/// -> bool
#let _is-theorion-qed-take-back(found, position) = {
  let next = found.at(position + 1, default: none)
  if next == none or next.func() != tree.typst-builtin-state-update {
    return false
  }
  let before = _theorion-qed-stack.at(found.at(position).location())
  _theorion-qed-stack.at(next.location()).len() < before.len()
}

/// The step back of one footnote, block equation or figure of a note, made where
/// the element stands, so a numbering that a `set` rule around it changes applies.
/// An element that only shows again has none.
///
/// - it (content): The element.
///
/// -> content, none
#let _build-take-back(it) = context {
  let key = _find-counting-key(it)
  if key == none { return }
  // An element that is shown again from another place of the document keeps its
  // place there, and does not count where it is shown. It is not behind the last
  // mark that starts a piece of outside content, as one that is made here is.
  let starts = counter(_outside-start-marker)
  if starts.at(it.location()) != starts.get() { return }
  if (
    it.func() == footnote
      or _is-numbered(it.at("numbering", default: auto), it.func())
  ) {
    counter(key).update((..levels) => levels
      .pos()
      .map(level => calc.max(0, level - 1)))
  }
}

/// Content that is not part of the slide, like a speaker note or the panel that
/// shows it: what it holds is not counted for the slide. Its footnotes, block
/// equations and figures keep their numbers and are stepped back where they stand.
/// Its headings are not numbered.
///
/// - body (content): The content.
///
/// -> content
#let _build-outside-slide(body) = {
  [#metadata(none)#_outside-start-marker]
  {
    show heading: set heading(numbering: none)
    show math.equation.where(block: true): it => it + _build-take-back(it)
    show figure: it => it + _build-take-back(it)
    show footnote: it => it + _build-take-back(it)
    body
  }
  [#metadata(none)#_outside-end-marker]
}

/// How an element that its counter counted moves it: a step of the level that a
/// heading has, a step of one for anything else.
///
/// - it (content): A queried element.
///
/// -> int, dictionary
#let _build-counted-event(it) = if it.func() == heading {
  (level: it.level)
} else {
  1
}

/// What happened to the counter `item` of elements between two places of the real
/// document, in the order of the document: `none` for a change of the counter,
/// and otherwise how far an element or a change made by Theorion moves it: 1 for
/// an element the counter counted, 0 for one it did not, -1 for the step that a
/// proof takes back, see `_is-theorion-qed-take-back`. It is what the document
/// resolved, whatever made it: the content of the slide, a `context`, or a
/// note-style citation, with the numbering that was in force where an element is,
/// so it does not depend on any value of a counter.
///
/// Needs a `context`.
///
/// - item (counter): A counter of elements.
/// - range (dictionary, none): `(start:, end:)`, none if it is not known yet.
///
/// -> array
#let _get-element-events(item, range) = {
  if range == none { return () }
  let key = item.update(0).key
  let change = tree.typst-builtin-counter-update
  let selected = change.where(key: key).or(key)
  // Only Theorion's proofs take a step of the equation counter back.
  if key == selector(math.equation) {
    selected = selected.or(
      tree.typst-builtin-state-update.where(
        key: _theorion-qed-stack.update(0).key,
      ),
    )
  }
  let found = _query-slide-content(selected, range.start, range.end)
  // An inline equation, like the QED symbol drawn as a number, counts nothing.
  found = found.filter(it => tree.is-update(it) or _is-countable(it))
  let events = ()
  for (position, it) in found.enumerate() {
    if it.func() == change {
      events.push(
        if _is-theorion-qed-take-back(found, position) {
          -1
        } else if it.at("label", default: none) == _covered-citation-label {
          // The content of the slide does not show it, so it is a step.
          1
        } else {
          none
        },
      )
    } else if _is-countable(it) {
      events.push(if _is-counted(it) { _build-counted-event(it) } else { 0 })
    }
  }
  events
}

/// The changes of the counter `item` of elements and the steps that its elements
/// make, in the order of the document. The nth change is the nth of `updates`,
/// which the content shows.
///
/// - item (counter): A counter of elements.
/// - events (array): See `_get-element-events`.
/// - updates (array): The changes that the content makes to the counter.
///
/// -> content
#let _build-replayed-events(item, events, updates) = {
  let key = item.update(0).key
  let next = 0
  for event in events {
    if event == none {
      updates.at(next)
      next += 1
    } else if type(event) == dictionary {
      item.step(level: event.level)
    } else if event == 1 {
      counter(key).step()
    } else if event == -1 {
      counter(key).update(i => i - 1)
    }
  }
}

/// The steps for the elements that the document counted, without any place among
/// the changes of the content, which come first.
///
/// - item (counter): A counter of elements.
/// - events (array): See `_get-element-events`.
///
/// -> content
#let _build-steps-behind(item, events) = {
  let steps = events.filter(event => event != none and event != 0)
  if steps.any(event => type(event) == dictionary) {
    // A heading steps on its own level.
    for event in steps { item.step(level: event.level) }
  } else if steps.sum(default: 0) != 0 {
    let total = steps.sum()
    item.update((..levels) => levels.pos().map(level => level + total))
  }
}

/// The announcements between two places of the real document, each with the place
/// it is at, in the order of the document.
///
/// Needs a `context`.
///
/// - range (dictionary, none): `(start:, end:)`, none if it is not known yet.
///
/// -> array
#let _get-announcements(range) = {
  if range == none { return () }
  query(selector(_announcement-label).after(range.start).before(range.end)).map(
    found => (closure: found.value.closure, location: found.location()),
  )
}

/// The counters of elements among `items` that the document counts, which
/// excludes the counter of headings where Theorion needs the headings in the dry
/// run instead.
///
/// - items (array): The items that the content changes.
/// - keep-headings (bool): See `_get-update-marks`.
///
/// -> array
#let _get-element-items(items, keep-headings) = (
  items
    .filter(_is-element-counter)
    .filter(item => not (keep-headings and _is-heading-counter(item)))
)

/// The steps of the headings in the preamble of a slide, which the last subslide
/// lacks. The document holds them, whether it holds the last subslide or not,
/// as the first page that a handout shows has the preamble. They come before the
/// value that the slide starts with.
///
/// Needs a `context`.
///
/// - items (array): The counters of elements, see `_get-element-items`.
/// - preamble-range (dictionary, none): Where the preamble of the slide is.
///
/// -> content
#let _build-preamble-heading-steps(items, preamble-range) = {
  let steps = none
  for item in items.filter(_is-heading-counter) {
    let found = _get-element-events(item, preamble-range)
    steps += _build-replayed-events(
      item,
      found.filter(event => event != none),
      (),
    )
  }
  steps
}

/// How content is replayed in the dry run for the items that it changes, given
/// the place in the real document that it was laid out at: the marks to filter it
/// with, and the content for the counters of elements, to put behind it.
///
/// The document knows where every element and every change of a counter of
/// elements stands, also those that a `context` makes, and the content knows what
/// its own changes do. If the document has as many changes of a counter as the
/// content shows, the nth one of them is the nth one of the content, and the
/// counter is replayed in the order of the document: a change where it is, a step
/// for every element that the document counted. If it has more, a `context` makes
/// changes that nothing can show, and the counter keeps the changes of the content
/// and takes a step for every element behind them.
///
/// Needs a `context`.
///
/// - items (array): The items that the content changes.
/// - content (content, array): The content as the dry run parses it.
/// - range (dictionary, none): Where it is in the real document.
/// - preamble-range (dictionary, none): Where the preamble of the slide is, for
///   the headings.
/// - keep-headings (bool): See `_get-update-marks`.
///
/// -> dictionary
#let _plan-replay(items, content, range, preamble-range, keep-headings) = {
  let element-items = _get-element-items(items, keep-headings)
  let events = element-items.map(item => _get-element-events(item, range))
  let probe = _get-update-marks(
    items,
    collected: element-items,
    keep-headings: keep-headings,
  )
  let shown = if _contains-item-change(probe, content) {
    _filter-content(probe, content, (:)).last()
  } else { (:) }
  // The nth announcement of the content is the nth one of the document.
  let announced = _get-announcements(range)
  let in-order = ()
  let behind = ()
  let replay = none
  for (item, found) in element-items.zip(events) {
    let updates = shown.at(repr(item.update(0).key), default: ())
    if updates.len() == found.filter(event => event == none).len() {
      in-order.push(item)
      replay += _build-replayed-events(item, found, updates)
    } else {
      behind.push(item)
      replay += _build-steps-behind(item, found)
    }
  }
  let marks = _get-update-marks(
    items,
    from-document: behind,
    collected: in-order,
    announced: announced,
    keep-headings: keep-headings,
  )
  (
    marks: marks,
    preamble-steps: _build-preamble-heading-steps(
      element-items,
      preamble-range,
    ),
    element-steps: replay,
  )
}

/// What `_build-theorem-environment-2x` needs for a slide whose content the
/// document does not hold: the last entry that the document stores for every
/// supplement, by `repr` of it, and the heading counter behind the preamble of the
/// slide. The heading counter is read here, because reading it in a `context` of
/// the dry run would need one more layout pass. None while the document does not
/// have the preamble yet.
///
/// Needs a `context`.
///
/// - preamble-range (dictionary, none): Where the preamble of the slide is.
///
/// -> dictionary, none
#let _get-stored-environments(preamble-range) = {
  if preamble-range == none { return none }
  (
    entries: _theorem-store
      .final()
      .map(entry => (repr([#entry.supplement]), entry))
      .to-dict(),
    heading: counter(heading).at(preamble-range.end),
  )
}

/// Plans the replay of content that the document does not hold, as a handout
/// does not show every subslide: from the content alone, with every element that
/// counts stepping its counter where the content has it. What a `context` makes
/// cannot be seen, like the equation of a theorem that a package builds in one,
/// unless its change is announced.
///
/// Needs a `context`.
///
/// - items (array): The items that the content changes.
/// - preamble-range (dictionary, none): Where the preamble of the slide is, which
///   the document holds, for the headings.
/// - keep-headings (bool): See `_get-update-marks`.
///
/// -> dictionary
#let _plan-content-replay(items, preamble-range, keep-headings) = (
  marks: _get-update-marks(
    items,
    keep-headings: keep-headings,
    counts-headings: true,
    environments: _get-stored-environments(preamble-range),
  ),
  preamble-steps: _build-preamble-heading-steps(
    _get-element-items(items, keep-headings),
    preamble-range,
  ),
  element-steps: none,
)

/// How the last subslide of the slide is replayed for the items that the slide
/// freezes, see `_plan-replay`.
///
/// Needs a `context`.
///
/// - items (array): The frozen items of the slide.
/// - last-subslide (content): The last subslide as the dry run parses it.
/// - keep-headings (bool): See `_get-update-marks`.
/// - slide-map (dictionary): The record of the slide, see `_get-document-map`.
/// - is-in-document (bool): Whether the document holds the last subslide, which
///   a handout does not if it does not show it. Then everything comes from the
///   content, see `_plan-content-replay`.
///
/// -> dictionary
#let _plan-last-subslide-replay(
  items,
  last-subslide,
  keep-headings,
  slide-map,
  is-in-document: true,
) = if is-in-document {
  _plan-replay(
    items,
    last-subslide,
    slide-map.last,
    slide-map.preamble,
    keep-headings,
  )
} else {
  _plan-content-replay(items, slide-map.preamble, keep-headings)
}

/// The counter that every element steps that one of the counters of elements
/// among `items` counts, or none if there is none of them. It moves whenever one
/// of them steps, so one read of it tells for all of them. A step that stands in
/// for a footnote, which a covered citation makes in a `context`, moves it too.
///
/// - items (array): Frozen items.
///
/// -> counter, none
#let _find-element-counter(items) = {
  let keys = items.filter(_is-element-counter).map(item => item.update(0).key)
  if keys.len() == 0 { return none }
  if selector(footnote) in keys {
    keys.push(_covered-citation-label)
  }
  counter(selector.or(..keys))
}

/// The header of the last subslide of the slide as the dry run replays it for the items that the slide freezes, see `_plan-replay`. Typst
/// lays the header out before the body, so it comes before the last subslide. A
/// header that shows no change of an item and makes no element that steps one,
/// like the title and the number of a slide, replays nothing. It is the header of
/// the first page only, the last subslide holds those of the pages behind it.
///
/// Needs a `context`.
///
/// - items (array): The frozen items of the slide.
/// - header (content): The header as the dry run builds it.
/// - keep-headings (bool): See `_get-update-marks`.
/// - slide-map (dictionary): The record of the slide, see `_get-document-map`.
/// - is-in-document (bool): Whether the document holds the header, see
///   `_plan-last-subslide-replay`.
///
/// -> content
#let _build-header-replay(
  items,
  header,
  keep-headings,
  slide-map,
  is-in-document: true,
) = {
  if not is-in-document {
    return _filter-to-item-updates(
      _plan-content-replay(items, none, keep-headings).marks,
      header,
    )
  }
  let range = slide-map.header
  let elements = _find-element-counter(items)
  let is-showing-change = _contains-item-change(
    _get-update-marks(items, keep-headings: keep-headings),
    header,
  )
  if (
    not is-showing-change
      and (
        range == none
          or elements == none
          or _read-at(elements, range.start) == _read-at(elements, range.end)
      )
  ) {
    return none
  }
  let plan = _plan-replay(items, header, range, none, keep-headings)
  _filter-to-item-updates(plan.marks, header)
  plan.element-steps
}

/// How all subslides of the slide are replayed for the items that the slide does
/// not freeze, which change on every subslide, see
/// `_plan-replay`.
///
/// Needs a `context`.
///
/// - items (array): The items that the slide does not freeze.
/// - subslides (array): The subslides as the dry run parses them.
/// - keep-headings (bool): See `_get-update-marks`.
/// - slide-map (dictionary): The record of the slide, see `_get-document-map`.
/// - is-in-document (bool): Whether the document holds all the subslides, see
///   `_plan-last-subslide-replay`.
///
/// -> dictionary
#let _plan-slide-replay(
  items,
  subslides,
  keep-headings,
  slide-map,
  is-in-document: true,
) = if is-in-document {
  _plan-replay(
    items,
    subslides,
    if slide-map.last != none {
      (start: slide-map.page-start, end: slide-map.last.end)
    },
    none,
    keep-headings,
  )
} else {
  _plan-content-replay(items, none, keep-headings)
}

/// Marks, in the dry run, the values that the slide with this ordinal starts
/// with.
///
/// - ordinal (int): The position of the slide in the document, from 1.
///
/// -> content
#let _mark-dry-run-slide-start(ordinal) = {
  let marker = _build-dry-run-marker(ordinal)
  [#metadata(none)#marker]
}

/// Marks where a page begins or ends, at the start of its header or the end of
/// its footer.
///
/// - position (str): `"start"` or `"end"`.
///
/// -> content
#let _mark-page(position) = {
  let marker = if position == "start" {
    _page-start-marker
  } else {
    _page-end-marker
  }
  [#metadata(none)#marker]
}

/// Marks, in the dry run, where the slide with this ordinal ends, to compare what
/// the dry run made of the slide with what the slide made of itself.
///
/// - ordinal (int): The position of the slide in the document, from 1.
///
/// -> content
#let _mark-dry-run-slide-end(ordinal) = {
  let marker = _build-dry-run-end-marker(ordinal)
  [#metadata(none)#marker]
}

/// How a frozen item is called in a warning. Theorion's counters are
/// dictionaries of functions, so they are named by the identifier that the label
/// of their step carries.
#let _describe-item(item) = {
  if not _is-theorion-counter(item) { return repr(item) }
  let step-label = str(_get-labels((item.step)()).first())
  "Theorion counter " + step-label.slice("richer-counter:step:".len())
}

/// Panics if a speaker note changes a frozen counter or state, or announces a
/// change.
///
/// - self (dictionary): The presentation context.
/// - note (content): The content of the note.
///
/// -> none
#let _assert-note-keeps-frozen-items(self, note) = {
  let items = _get-frozen-items(self)
  let updated = _get-changes(note).updated
  // Without freezing there are no items, so an announcement is no harm either.
  assert(
    items.len() == 0 or auto not in updated,
    message: "speaker notes may not use touying-notify-contextual-update. Announce the change in the slide instead.",
  )
  // A Theorion counter has no key to look for.
  for item in items.filter(item => not _is-theorion-counter(item)) {
    assert(
      item.update(0).key not in updated,
      message: "speaker notes may not change frozen counters or states, but one changes "
        + _describe-item(item)
        + ". Make the change in the slide instead.",
    )
  }
}

/// What Theorion works a counter out with, besides the counter itself: how many
/// levels of the headings it shows, and how it fills them up. The values of its
/// updates are cut to those levels when the counter is read, with the settings in
/// force where it is read.
///
/// Needs a `context`.
#let _get-theorion-settings(item, loc) = (
  (item.get-inherited-levels)(loc),
  (item.get-zero-fill)(loc),
  (item.get-leading-zero)(loc),
)

/// A warning for every frozen item of the slide with this ordinal that ends with
/// another value in the dry run than in the slide. The dry run holds what the
/// code of the slide shows and the changes that are announced, so a difference
/// is a change in a `context` that was not announced. Typst only reports the
/// warnings of the last layout pass, so one from an early pass is not shown.
///
/// Needs a `context`.
///
/// - ordinal (int): The position of the slide in the document, from 1.
/// - items (array): The frozen items of the slide.
/// - slide-map (dictionary): The record of the slide, see `_get-document-map`.
///
/// -> content
#let _build-dry-run-mismatch-warnings(ordinal, items, slide-map) = {
  let last-subslide = slide-map.last
  let dry-end = _build-dry-run-end-marker(ordinal)
  if last-subslide == none or query(dry-end).len() != 1 { return none }
  let real-end = last-subslide.end
  for item in items.filter(item => not _is-append-only(item)) {
    // The slide and the dry run are read here, at the end of the document. A
    // Theorion counter whose settings were changed since the slide would be read
    // with other settings than it has there, so the two cannot be compared.
    if (
      _is-theorion-counter(item)
        and _get-theorion-settings(item, real-end)
          != _get-theorion-settings(item, here())
    ) {
      continue
    }
    let in-slide = _read-at(item, real-end)
    let in-dry-run = _read-at(item, dry-end)
    if in-slide != in-dry-run {
      warning(
        "on slide "
          + str(ordinal)
          + ", "
          + _describe-item(item)
          + " ends with "
          + repr(in-slide)
          + ", but the dry run has "
          + repr(in-dry-run)
          + ". Announce changes in a context with touying-notify-contextual-update."
          + if _is-theorion-counter(item)
            and (item.get-inherited-levels)(real-end) > 0 {
            " If the counter takes the levels of headings and no heading has a number yet, `set-leading-zero(true)` of Theorion keeps its count."
          },
      )
    }
  }
}

/// Takes off `item` the entries that the previous subslide has added, which is
/// what rewinding it to the start of the slide comes to. The number of entries is
/// the length now less the length where the previous subslide started, and a
/// subslide adds the same number whatever it started with.
///
/// Needs a `context`.
///
/// - previous (location): Where the body of the previous subslide starts.
#let _drop-previous-subslide-entries(item, previous) = {
  let now = item.get().len()
  // Most decks never add an entry.
  if now == 0 { return }
  let added = now - item.at(previous).len()
  if added > 0 {
    item.update(entries => entries.slice(0, entries.len() - added))
  }
}

/// The footnotes and the steps that stand in for one between `start` and `end`,
/// counted, or none if the counter changes there in another way, which only the
/// dry run knows to undo.
///
/// Needs a `context`.
#let _count-footnotes(start, end) = {
  let found = _query-slide-content(
    tree
      .typst-builtin-counter-update
      .where(key: selector(footnote))
      .or(footnote),
    start,
    end,
  )
  let changes = found.filter(tree.is-update)
  let placeholders = changes.filter(it => (
    it.at("label", default: none)
      in (
        _covered-footnote-label,
        _covered-citation-label,
      )
  ))
  if changes.len() > placeholders.len() { return none }
  let footnotes = found.filter(it => (
    not tree.is-update(it) and _is-countable(it)
  ))
  footnotes.len() + placeholders.len()
}

/// The rewind of the footnote counter that needs no value: the steps of the
/// footnotes that the previous subslide made on its pages, header and footer
/// included, taken back. The document has them, also those of a note-style
/// citation, as soon as Typst made them, and their number does not depend on any
/// rewind. None if the previous subslide changes the counter itself.
///
/// Needs a `context`.
///
/// - previous (dictionary): Where the previous subslide starts, see
///   `_build-rewind`. The later subslides start behind the preamble of the slide,
///   so the footnotes of that preamble are not taken back.
///
/// -> content, none
#let _build-footnote-take-back(previous) = {
  let count = if previous.slide-start == none {
    _count-footnotes(previous.page-start, here())
  } else {
    let header = _count-footnotes(previous.page-start, previous.slide-start)
    let body = _count-footnotes(previous.body-start, here())
    if header != none and body != none { header + body }
  }
  if count == none { return none }
  // A layout pass can count footnotes that the next one no longer has, like a
  // citation that turns into a reference to an earlier footnote of the page.
  counter(footnote).update(n => calc.max(0, n - count))
}

/// Whether the previous subslide leaves `item` with the value it found. On the
/// first subslide of a slide that is the value behind the preamble, which the
/// later subslides start from, so the preamble does not count, and the header,
/// which comes before the preamble, must leave the item alone too.
///
/// Needs a `context`.
///
/// - item (any): A counter or a state.
/// - previous (dictionary): Where the previous subslide starts, see
///   `_build-rewind`.
///
/// -> bool
#let _is-unchanged(item, previous) = {
  let now = _read-at(item, here())
  if previous.slide-start == none {
    return _read-at(item, previous.page-start) == now
  }
  (
    _read-at(item, previous.page-start) == _read-at(item, previous.slide-start)
      and _read-at(item, previous.body-start) == now
  )
}

/// The events of the elements of `item` and the changes to its counter, which
/// the previous subslide made on its pages, header and footer included, as
/// `_get-element-events` has them. The later subslides start behind the preamble
/// of the slide, so what that preamble makes is not among them.
///
/// Needs a `context`.
///
/// - item (counter): A counter of elements.
/// - previous (dictionary): Where the previous subslide starts, see
///   `_build-rewind`.
///
/// -> array
#let _get-previous-subslide-events(item, previous) = {
  if previous.slide-start == none {
    _get-element-events(item, (start: previous.page-start, end: here()))
  } else {
    (
      _get-element-events(
        item,
        (start: previous.page-start, end: previous.slide-start),
      )
        + _get-element-events(item, (start: previous.body-start, end: here()))
    )
  }
}

/// Whether the previous subslide left `item` as it found it, so that it has the
/// value already that the subslide starts from.
///
/// A counter of elements is told from the elements and changes in the document,
/// the others from their values. An item that the content changes in plain view
/// is never left alone, as a set to a number or a change in a `context` of a
/// package can leave an item as it was in one layout pass and not in the next.
///
/// Needs a `context`.
///
/// - item (any): A frozen item.
/// - previous (dictionary): Where the previous subslide starts and what it
///   changes, see `_build-rewind`.
///
/// -> bool
#let _is-left-alone(item, previous) = {
  let updated = previous.changes.updated
  if _is-theorion-counter(item) or auto in updated { return false }
  if item.update(0).key in updated { return false }
  if _is-element-counter(item) {
    return _get-previous-subslide-events(item, previous).all(event => (
      event == 0
    ))
  }
  _is-unchanged(item, previous)
}

/// Sets every item that the previous subslide changed back to the value that the
/// later subslides of the slide start from: the value the slide started with,
/// behind its preamble. Before the dry run has been laid out, in the first
/// passes, nothing is set from it. The footnote counter takes back the footnotes
/// that the previous subslide made instead, as the document has them before the
/// dry run does. The states that a slide only adds entries to lose the entries
/// that the previous subslide added instead, as many as it made, which only
/// needs the length of the state at two places of the slide and so no value from
/// the dry run.
///
/// An item that the previous subslide left alone is not set: a set to the value
/// it has would be an element that the document did not have before the dry
/// run, which costs a layout pass.
///
/// Needs a `context`.
///
/// - items (array): The frozen items of the slide.
/// - previous (dictionary): Where the previous subslide starts: `body-start`,
///   behind the preamble, `page-start`, at the start of its first page, and
///   `slide-start`, before the preamble, none unless it is the first subslide.
///   `changes` are what its content changes, see `_get-changes`.
#let _build-rewind(items, previous) = {
  let append-only = items.filter(_is-append-only)
  for item in append-only {
    _drop-previous-subslide-entries(item, previous.body-start)
  }
  let marker = _build-dry-run-marker(_slide-ordinal.get().first())
  let markers = query(marker)
  assert(
    markers.len() <= 1,
    message: "a theme is applied more than once, so the slides are laid out twice. Apply one theme per document. If there is only one, this is a bug in touying, please report it.",
  )
  // Before the dry run is there, only the footnotes are taken back.
  let candidates = if markers.len() == 1 {
    items.filter(item => item not in append-only)
  } else if items.contains(counter(footnote)) {
    (counter(footnote),)
  } else {
    ()
  }
  let changed = candidates.filter(item => not _is-left-alone(item, previous))
  let take-back = if changed.contains(counter(footnote)) {
    _build-footnote-take-back(previous)
  }
  if markers.len() == 1 {
    for item in changed {
      if take-back != none and item == counter(footnote) { continue }
      _set-item(item, _read-at(item, marker))
    }
  }
  take-back
}

/// What a subslide starts with, at the start of the header of its first page,
/// which Typst lays out before the body: `reset` on the first page of a slide,
/// and the rewind of `items` on a later one. A subslide that runs over several
/// pages has its header on each of them, and only the first starts it.
///
/// - subslide (int): The number of the subslide.
/// - reset (content, none): What the first page of a slide starts with.
/// - items (array): The items to rewind, none on the first page of a slide. The
///   page before a later page is the one with the mark before it, which is the
///   previous subslide, or the previous subslide that is shown in a handout.
/// - changes (dictionary): What the content of the previous subslide changes,
///   see `_get-changes`.
///
/// -> content
#let _build-subslide-start(subslide, reset, items, changes) = {
  if reset == none and items.len() == 0 { return none }
  context {
    // A page that continues a subslide finds the mark of its body last, as the
    // body of every subslide starts with one and every slide ends with one.
    let count = counter(_subslide-marks).get().first()
    let previous = if count > 0 { query(_subslide-marks).at(count - 1) }
    // The mark at the end of a slide has no subslide.
    let is-subslide-mark = (
      previous != none and type(previous.value) == dictionary
    )
    if is-subslide-mark and previous.value.subslide == subslide { return }
    reset
    if (
      items.len() > 0
        and is-subslide-mark
        and previous.value.subslide < subslide
    ) {
      let slide-start = if previous.value.is-first {
        let ordinal = _slide-ordinal.get().first()
        query(_slide-ordinal-steps).at(ordinal - 1).location()
      }
      _build-rewind(items, (
        body-start: previous.location(),
        page-start: _get-page-start(previous.location()),
        slide-start: slide-start,
        changes: changes,
      ))
    }
  }
}

/// The label of the marks that a slide with a label leaves on every page, where a
/// recalled copy of the slide goes back in time to.
#let _recall-source-label(key) = label("touying-recall-source:" + key)

/// Counts the recalled slides that a page is in, so that a page can tell whether
/// it is in a copy. It is stepped on the first page of a copy and stepped back
/// behind its last page. The slide counter cannot tell, as a copy has the number
/// of the slide it copies.
#let _recalled-flag = counter("touying-recalled-slide")

/// The hanging indent that the invisible headings of a copy carry. It changes
/// nothing for a heading that is not drawn, and lets `utils.current-heading` tell
/// them from the headings of the document without a query of its own.
#let _recalled-heading-indent = 0.0173pt

/// Whether `it`, a heading, is one that a copy of a slide printed.
///
/// - it (content): A heading.
///
/// -> bool
#let _is-recalled-heading(it) = (
  it.at("hanging-indent", default: auto) == _recalled-heading-indent
)

/// Whether the page is in a recalled slide.
///
/// Needs a `context`.
///
/// -> bool
#let _is-in-recalled-slide() = _recalled-flag.get().first() > 0

/// The label of the mark that a recalled copy leaves where it starts, to which
/// the copy goes back in time when it ends.
#let _recall-start-label(copy) = label("touying-recall-start:" + copy)

/// The marker in the dry run where the slide with this ordinal starts, before
/// its preamble. Only the slides that can be recalled have it.
#let _build-dry-run-origin(ordinal) = label(
  "touying-frozen-dry-run-origin-" + str(ordinal),
)

/// Marks, in the dry run, where a slide that can be recalled starts, before its
/// preamble, for the copies of it to go back to.
///
/// - ordinal (int): The position of the slide in the document, from 1.
///
/// -> content
#let _mark-dry-run-slide-origin(ordinal) = {
  [#metadata(none)#_build-dry-run-origin(ordinal)]
}

/// Marks where a page of a slide begins, behind what the page does to the slide
/// counter, for a recalled copy of the slide to go back to. A slide that has no
/// label cannot be recalled, and leaves none.
///
/// - keys (array): The names under which the slide can be recalled.
/// - subslide (int): The subslide that the page shows.
/// - is-start (bool): Whether the page starts the slide, which is then
///   numbered behind the mark.
///
/// -> content
#let _build-recall-source(keys, subslide, is-start) = {
  for key in keys {
    [#metadata((subslide: subslide, is-start: is-start))#_recall-source-label(
        key,
      )]
  }
}

/// The items that a recalled slide takes from the slide it recalls and gives
/// back: the frozen items of the slide, and nothing else. What the dry run knows
/// comes from it, the states that only entries are added to from the document.
/// The page counter, which numbers the pages, and what touying keeps for itself
/// are left out.
///
/// - self (dictionary): The presentation context of the slide.
/// - freezes (bool): Whether the slide freezes its items.
///
/// -> dictionary
#let _get-recall-items(self, freezes) = {
  let items = _list-frozen-items(self)
    .dedup()
    .filter(item => {
      if type(item) not in (counter, state) { return true }
      let key = item.update(0).key
      key != page and not (type(key) == str and key.starts-with("touying"))
    })
  // The dry run has a value for what the slide freezes, but not for the states
  // that only entries are added to.
  let is-in-dry-run(item) = freezes and not _is-append-only(item)
  (
    dry: items.filter(is-in-dry-run),
    read: items.filter(item => (
      not is-in-dry-run(item) and not _is-append-only(item)
    )),
    doc: items.filter(_is-append-only),
  )
}

/// The place that the items of a recalled copy take their values from, on its
/// page that shows `subslide`: in the document the start of that page of the
/// original slide, in the dry run the start of the slide for its first subslide,
/// and the value that its later subslides start from for the others.
///
/// Needs a `context`.
///
/// - recall (dictionary): See `_build-recall-page-start`.
/// - subslide (int): The subslide that the page shows.
///
/// -> dictionary, none
#let _find-recall-source(recall, subslide) = {
  let marks = query(_recall-source-label(recall.source)).filter(mark => (
    mark.value.subslide == subslide
  ))
  if marks.len() == 0 { return none }
  let location = marks.first().location()
  // The page that starts the slide has its mark in the header, in front of the
  // step of the ordinal in the body.
  let is-start = marks.first().value.is-start
  let ordinal = (
    _slide-ordinal.at(location).first() + if is-start { 1 } else { 0 }
  )
  let dry-marker = if is-start {
    _build-dry-run-origin(ordinal)
  } else {
    _build-dry-run-marker(ordinal)
  }
  (
    location: location,
    is-start: is-start,
    dry-marker: if query(dry-marker).len() == 1 { dry-marker },
  )
}

/// What the slide counter has to move by, to show on the copy the number that the
/// slide shows. It moves by a difference, so that it is where it was after the copy
/// without any value being read for it: a value read here would be the one that
/// the copy before has put there.
///
/// Needs a `context`.
///
/// - recall (dictionary): See `_build-recall-page-start`.
/// - source (location): Where the slide has its number.
///
/// -> int
#let _get-slide-counter-shift(recall, source) = {
  let starts = query(_recall-start-label(recall.copy))
  if starts.len() == 0 { return 0 }
  let shown = recall.slide-counter.at(source).first()
  let found = recall.slide-counter.at(starts.first().location()).first()
  shown - found
}

/// What a recalled page starts with, at the start of the header of its first
/// page, which Typst lays out before the body: every item that the copy gives
/// back is set to the value it had at the start of the page of the slide it
/// copies. A page that continues a subslide starts nothing.
///
/// - recall (dictionary): `source`, the name that the slide is recalled by,
///   `copy`, the name of the copy, `dry` and `read`, the items, see
///   `_get-recall-items`, `slide-counter`, the counter that numbers the slides,
///   and `is-first`, whether it is the first page of the copy.
/// - subslide (int): The subslide that the page shows.
/// - reset (content, none): What the first page of a slide starts with.
///
/// -> content
#let _build-recall-page-start(recall, subslide, reset) = {
  if recall.at("is-first", default: false) {
    [#metadata(none)#_recall-start-label(recall.copy)]
    _recalled-flag.step()
  }
  context {
    let count = counter(_subslide-marks).get().first()
    let previous = if count > 0 { query(_subslide-marks).at(count - 1) }
    if (
      previous != none
        and type(previous.value) == dictionary
        and previous.value.subslide == subslide
    ) {
      return
    }
    let source = _find-recall-source(recall, subslide)
    // The copy is laid out before the slide has a mark in the first layout pass.
    if source == none { return }
    if recall.at("is-first", default: false) {
      let shift = _get-slide-counter-shift(recall, source.location)
      recall.slide-counter.update(n => n + shift)
    }
    // A first page that is not the first subslide prints the headings of the
    // slide, as the original does on its first subslide, so the heading counter
    // comes from where the slide starts and the headings step it to the number
    // that the page has.
    let heading-source = if (
      recall.at("is-first", default: false) and subslide != 1
    ) {
      _find-recall-source(recall, 1)
    }
    if source.dry-marker != none {
      for item in recall.dry {
        let from = if (
          heading-source != none
            and heading-source.dry-marker != none
            and _is-heading-counter(item)
        ) { heading-source } else { source }
        _set-item(item, _read-for-recall(item, from.dry-marker))
      }
    }
    // What the slide does not freeze is what its previous subslide leaves it,
    // which the dry run only knows where the slide starts.
    let (from-dry, from-document) = if (
      source.dry-marker != none and source.is-start
    ) {
      (recall.read, recall.doc)
    } else {
      ((), recall.read + recall.doc)
    }
    for item in from-dry {
      _set-item(item, _read-for-recall(item, source.dry-marker))
    }
    for item in from-document {
      _set-item(item, _read-for-recall(item, source.location))
    }
    reset
  }
}

/// What the last page of a recalled copy ends with, at the end of its footer,
/// which Typst lays out behind the body, so that the footer still shows the
/// numbers of the slide it copies: every item that the copy has set goes back to
/// the value it had where the copy started.
///
/// - recall (dictionary): See `_build-recall-page-start`.
///
/// -> content
#let _build-recall-end(recall) = context {
  // The footer of a page before the last one that the slide runs over comes
  // first. Only when the body has ended, so has the slide.
  if (
    counter(_last-subslide-end-marker).get().first()
      != _slide-ordinal.get().first()
  ) {
    return
  }
  _recalled-flag.update(n => calc.max(0, n - 1))
  let starts = query(_recall-start-label(recall.copy))
  if starts.len() == 0 { return }
  let source = _find-recall-source(recall, recall.first-subslide)
  if source == none { return }
  let shift = _get-slide-counter-shift(recall, source.location)
  recall.slide-counter.update(n => n - shift)
  // The dry run holds the value that the copy started with, for the items that
  // it keeps. It does not know what a `context` changes without telling, so the
  // value that the document has is checked against it.
  let ordinal = _slide-ordinal.get().first()
  let marker = _build-dry-run-marker(ordinal)
  if query(marker).len() == 1 {
    for item in recall.dry + recall.read {
      _set-item(item, _read-for-recall(item, marker))
    }
    for item in recall.read {
      let before = _read-for-recall(item, starts.first().location())
      let held = _read-for-recall(item, marker)
      if before != held {
        warning(
          "on the recalled slide "
            + str(ordinal)
            + ", "
            + _describe-item(item)
            + " is "
            + repr(before)
            + " before it, but the dry run has "
            + repr(held)
            + ". Announce changes in a context with touying-notify-contextual-update.",
        )
      }
    }
  }
  for item in recall.doc {
    _set-item(item, _read-for-recall(item, starts.first().location()))
  }
}

/// A copy of content that is somewhere else in the document, like a labelled
/// figure, block or theorem. It shows what the original shows, with the numbers
/// that the original has, and leaves every counter and state as it found it.
///
/// An element that is shown again keeps its place in the document, so its number
/// is the one it has there, like a reference to it. What is made again from it
/// has places of its own and counts again, and so does what the copy changes in
/// metadata, like the steps of a Theorion counter or a counter of your own. So
/// every item that the copy changes or counts is set to the value it had where
/// the original is, in front of the copy, and set to the value it had in front of
/// the copy behind it, where the slide goes on. The copy is outside the slide,
/// its elements are not counted for it.
///
/// Needs a `context`.
///
/// - self (dictionary): The presentation context.
/// - source (location): Where the original is, or where it starts.
/// - original (content): The original, or the content that the copy is made of.
/// - copy (content): The copy.
/// - is-rebuilt (bool): Whether the copy is a new element made from the original.
///
/// -> content
#let _build-copy-of-content(self, source, original, copy, is-rebuilt) = {
  // Only the frozen items travel, and of them only what the original changes or
  // counts, so that nothing else has a value read for it, which costs layout
  // passes.
  let (read: read, doc: doc, ..) = _get-recall-items(self, false)
  let changes = _get-changes(original)
  let is-touched(item) = if _is-theorion-counter(item) {
    let labels = _get-labels((item.step)()) + _get-labels((item.update)((0,)))
    changes.updated.any(key => key in labels)
  } else {
    let key = item.update(0).key
    key in changes.updated or key in changes.counted
  }
  let items = (read + doc)
    .filter(is-touched)
    .filter(item => not _is-heading-counter(item))
  let is-counting(item) = _is-element-counter(item)
  let counters = items.filter(is-counting)
  let others = items.filter(item => not is-counting(item))
  // The element of a copy is the original itself, which shows its own number and
  // counts nothing, unless the label that the call gives it makes a new one. A
  // new one counts itself on top of what it is found with.
  let own-key = if (
    is-rebuilt
      and type(original) == content
      and _is-countable(original)
      and _is-counted(original)
  ) {
    _find-counting-key(original)
  }
  let start = here()
  let shifts = counters.map(item => (
    _read-at(item, source).first()
      - _read-at(item, start).first()
      - if own-key != none and item == counter(own-key) { 1 } else { 0 }
  ))
  let before = others.map(item => _read-for-recall(item, start))
  for (item, shift) in counters.zip(shifts) {
    if shift != 0 { item.update(n => calc.max(0, n + shift)) }
  }
  for item in others { _set-item(item, _read-for-recall(item, source)) }
  _build-outside-slide(copy)
  for (item, shift) in counters.zip(shifts) {
    if shift != 0 { item.update(n => calc.max(0, n - shift)) }
  }
  for (item, value) in others.zip(before) { _set-item(item, value) }
}

/// The dry run of a recalled slide. It holds nothing, as the slide leaves every
/// item as it found it, so the slides after it start from the same values.
///
/// - ordinal (int): The position of the slide in the document, from 1.
///
/// -> content
#let _build-recalled-dry-run(ordinal) = {
  _mark-dry-run-slide-start(ordinal)
  _mark-dry-run-slide-end(ordinal)
}

/// The slides the dry run covers, the index of the first, and the items they
/// change, or none when no slide is animated.
///
/// Needs a `context`.
///
/// -> dictionary, none
#let _get-dry-run-slides() = {
  let slides = query(_slide-start-marker)
  let animated = range(slides.len()).filter(position => {
    slides.at(position).value.is-animated
  })
  // A copy of a slide gives back what it changes from the dry run, which has to
  // start with the slide it copies.
  let recalled = slides
    .map(slide => slide.value.recall-of)
    .filter(name => name != none)
  let copied = if recalled.len() == 0 { () } else {
    range(slides.len()).filter(position => {
      slides.at(position).value.names.any(name => name in recalled)
    })
  }
  let starts = animated + copied
  if starts.len() == 0 { return none }
  // A handout starts at the very first slide, so that its values come from the
  // dry run alone.
  let first = if slides.first().value.starts-dry-run { 0 } else {
    calc.min(..starts)
  }
  let dry-run-slides = slides.slice(first)
  (
    first: first,
    slides: dry-run-slides,
    items: dry-run-slides.map(slide => slide.value.items).flatten().dedup(),
  )
}

/// What a handout does at the end of a slide whose subslides it does not all
/// show, so that the next slide starts with the values that the presentation has
/// there: sets the items to what the dry run holds at the end of the slide, which
/// is what the presentation leaves them with. The items in `except` are left
/// alone, as the last page shown has already left them there. It belongs to the
/// end of the footer, behind everything that the page makes, as the dry run holds
/// the footer of the slide too. The last slide has nothing behind it.
///
/// - except (array): Items that the slide has already left as it should.
///
/// -> content
#let _build-catch-up(except) = context {
  let ordinal = _slide-ordinal.get().first()
  if ordinal == _slide-ordinal.final().first() { return }
  // A footer lies on every page that the body runs over. Only the last of them
  // is behind the end of the body.
  if counter(_last-subslide-end-marker).get().first() < ordinal { return }
  let marker = _build-dry-run-end-marker(ordinal)
  // Before the dry run is laid out, in the first layout pass, there is nothing to
  // read. The items come from the one marker that starts the dry run: reading
  // them from the start of every slide would give each page of the document a
  // query result as long as the document.
  if query(marker).len() != 1 { return }
  let start = query(_dry-run-start-marker)
  if start.len() != 1 { return }
  for item in start.first().value.items {
    if item not in except and not _is-append-only(item) {
      _set-item(item, _read-at(item, marker))
    }
  }
}

/// The dry run: every slide from the first slide it covers to the last slide,
/// laid out once, hidden and out of the flow. Put it at the end of every slide's
/// last subslide, only the last slide of the document emits it.
///
/// It runs to the last slide so that it ends with the values the document ends
/// with. It starts from the values at the first slide it covers, as nothing
/// before that is rewound, and the slides in between are in it even when they
/// are not animated, as they change the items too. Every slide is kept for the
/// items of all of them, so that a slide that freezes less still changes the
/// items of the others.
///
/// -> content
#let _build-dry-run-region() = context {
  if _slide-ordinal.get() == _slide-ordinal.final() {
    let dry-run = _get-dry-run-slides()
    if dry-run != none and dry-run.items.len() > 0 {
      let (first, slides: dry-run-slides, items) = dry-run
      // Whether a heading stays in the dry run, for every slide: its numbers are
      // worked out from the headings where the slide starts.
      let slide-keeps-headings = dry-run-slides.map(
        slide => _is-taking-heading-levels(
          items,
          slide.location(),
        ),
      )
      // The headings of the document are only looked for if one of the slides
      // needs them, as one walk through all of them costs time.
      let (slides: slide-maps, entries: all-entries) = _get-document-map(
        change-labels: if slide-keeps-headings.any(keep => keep) {
          _get-update-marks(items).labels
        },
      )
      let first-start = slide-maps.at(first).page-start
      [#metadata((items: items))#_dry-run-start-marker]
      place(hide({
        // Start from the values at the first animated slide, as the region lies
        // behind all the slides.
        for item in items.filter(item => not _is-append-only(item)) {
          _set-item(item, _read-at(item, first-start))
        }
        for (position, slide) in dry-run-slides.enumerate() {
          let keep-headings = slide-keeps-headings.at(position)
          let slide-numbering = slide.value.numbering
          set heading(numbering: slide-numbering.heading)
          set math.equation(numbering: slide-numbering.equation)
          set figure(numbering: slide-numbering.figure)
          (slide.value.build-dry-run)(
            first + position + 1,
            items,
            keep-headings,
            position == dry-run-slides.len() - 1,
            slide-maps.at(first + position, default: _missing-slide-record),
            if keep-headings {
              all-entries.at(first + position, default: none)
            },
          )
        }
        for (position, slide) in dry-run-slides.enumerate() {
          _build-dry-run-mismatch-warnings(
            first + position + 1,
            slide.value.items,
            slide-maps.at(first + position, default: _missing-slide-record),
          )
        }
      }))
      [#metadata(none)#_dry-run-end-marker]
    }
  }
}
