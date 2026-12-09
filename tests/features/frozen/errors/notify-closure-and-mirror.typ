// A closure is the change itself, so it takes no `mirror:`. This file has to fail
// to compile with the message below, see `.github/scripts/frozen-errors.sh`.

#import "/lib.typ": *
#import themes.simple: *

#let c = counter("c")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (c,)),
)

#slide[
  #touying-notify-contextual-update(() => c.step(), mirror: () => c.step())
  #pause
  Second
]
