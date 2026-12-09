// A recall in a slide looks at elements that already exist. A figure on the next
// slide comes later, so the recall is an error with the message below, see
// `.github/scripts/frozen-errors.sh`.
#import "/lib.typ": *
#import themes.simple: *
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(new-section-slide-fn: none),
)
#slide[#touying-recall(<later>)]
#slide[#figure(rect(), caption: [Later]) <later>]
