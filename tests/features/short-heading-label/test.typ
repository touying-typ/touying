#import "/lib.typ": *
#import themes.simple: *

#show: simple-theme.with(aspect-ratio: "16-9")

// The short heading of a heading: a short version written with `short-heading`
// first, then the label converted by `convert-label-to-short-heading`, which is
// `none` by default, then the body.

== A heading with a label <section:my-section>

== A heading with a written short version and a label #short-heading[Written] <section:other-section>

== A heading without a label

#context {
  let labelled = query(<section:my-section>).first()
  let written = query(<section:other-section>).first()
  let plain = query(heading.where(level: 2)).last()
  let with-converter(convert) = (
    methods: (convert-label-to-short-heading: convert),
  )

  // `none`, the default, converts no label, and without `self` none is used.
  assert.eq(utils._short-heading(labelled), labelled.body)
  assert.eq(
    utils._short-heading(self: with-converter(none), labelled),
    labelled.body,
  )
  // `auto` converts the label as `section:my-section` is `My Section`.
  assert.eq(
    utils._short-heading(self: with-converter(auto), labelled),
    "My Section",
  )
  // A function converts it as it likes.
  assert.eq(
    utils._short-heading(
      self: with-converter((self: none, lbl) => upper(lbl)),
      labelled,
    ),
    "SECTION:MY-SECTION",
  )
  // The written short version comes first, whatever the converter is.
  assert.eq(
    utils._short-heading(self: with-converter(auto), written),
    [Written],
  )
  // A heading without a label shows its body.
  assert.eq(
    utils._short-heading(self: with-converter(auto), plain),
    plain.body,
  )
}
