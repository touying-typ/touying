// `frozen-counters` and `frozen-states` take counters, states and Theorion's
// counters. Anything else is an error that names what was given. This file has
// to fail to compile with the message below, see `.github/scripts/frozen-errors.sh`.

#import "/lib.typ": *
#import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: ("not a counter",)),
)

#slide[
  First
  #pause
  Second
]
