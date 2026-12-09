// A speaker note may not announce a change. This file has to fail to compile with
// the message below, see `.github/scripts/frozen-errors.sh`.

#import "/lib.typ": *
#import themes.simple: *

#let c = counter("c")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(show-notes-on-second-screen: right, frozen-counters: (c,)),
)

#slide[
  First
  #speaker-note[#touying-notify-contextual-update(() => c.update(1))]
  #pause
  Second
]
