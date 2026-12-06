// Shared by the tests in this folder.
//
// A deck is built in code. Every slide changes an item once, writes down what the
// item holds in every subslide, and the check compares each record with the value
// that one change per slide gives. A wrong value, or a deck that does not settle
// within Typst's five layout passes, ends up in the final records.

/// What a subslide writes down about an item.
///
/// - slide (int): The slide the record is made on.
/// - value (any): What the item holds there.
/// - group (str, none): Which of the checks of a document the record belongs to,
///   when it has more than one.
///
/// -> content
#let build-record(slide, value, group: none) = [#metadata((
  slide: slide,
  value: value,
  group: group,
))<frozen-record>]

/// The value after `slide + 1` slides that each apply `change` once.
///
/// - change (function): `value => value`.
/// - start (any): The value before the first slide.
/// - slide (int): The slide, from 0.
///
/// -> any
#let get-value-after(change, start, slide) = {
  let value = start
  for _ in range(slide + 1) { value = change(value) }
  value
}

/// Asserts that every record of every slide is the expected one, and that there
/// are as many records as the deck has subslides.
///
/// - expected (function): `slide => value`.
/// - subslides (array): The number of subslides of every slide, in order.
/// - group (str, none): Only the records of this group.
///
/// -> content
#let check-records(expected, subslides, group: none) = context {
  let records = query(<frozen-record>).filter(record => (
    record.value.group == group
  ))
  assert.eq(
    records.len(),
    subslides.sum(),
    message: "expected one record per subslide in group "
      + repr(group)
      + ", so the deck is not animated as intended",
  )
  for record in records {
    let (slide, value, ..) = record.value
    assert.eq(
      value,
      expected(slide),
      message: "group "
        + repr(group)
        + ", slide "
        + str(slide)
        + " holds "
        + repr(value)
        + " on a subslide",
    )
  }
}

/// A bibliography of one book, cited as `@knuth`.
#let bib-knuth = bytes(
  "@book{knuth, author={Knuth}, title={The Art}, publisher={P}, year={1968}}",
)

/// The same book, cited as `@k`.
#let bib-k = bytes(
  "@book{k, author={Knuth}, title={The Art}, publisher={P}, year={1968}}",
)
