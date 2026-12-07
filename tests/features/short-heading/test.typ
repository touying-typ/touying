#import "/lib.typ": *
#import themes.simple: *

#show: simple-theme.with(aspect-ratio: "16-9")

// A heading with a short version shows it where the long one does not fit the
// width of its container, and the long one where it fits. A heading without a
// short version is laid out as before.

== A very long heading that does not fit narrow places #short-heading[Short heading]

#box(width: 4cm, stroke: gray, utils.display-current-heading(level: 2))

#box(width: 20cm, stroke: gray, utils.display-current-heading(level: 2))

#box(width: 4cm, stroke: gray, utils.display-current-short-heading(level: 2))

== A heading without a short version stays as it is

#box(width: 4cm, stroke: gray, utils.display-current-heading(level: 2))

#box(width: 20cm, stroke: gray, utils.display-current-heading(level: 2))
