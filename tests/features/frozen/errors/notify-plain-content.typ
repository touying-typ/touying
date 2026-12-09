// `touying-notify-contextual-update` takes content only when it has a `context`
// that hides a change. Plain content is an error: nothing in it is hidden from
// touying, so the change would be counted by the slide and again by the mirror.
// This file has to fail to compile with the message below, see `.github/scripts/frozen-errors.sh`.

#import "/lib.typ": *
#import themes.simple: *

#let c = counter("c")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(frozen-counters: (c,)),
)

#slide[
  #touying-notify-contextual-update(c.step(), mirror: () => c.step())
  #pause
  Second
]
