// A speaker note may not change a frozen counter or state, nor announce a change,
// as the dry run does not see notes. This file has to fail to compile with the
// message below, see `.github/scripts/frozen-errors.sh`.

#import "/lib.typ": *
#import themes.simple: *

#let c = counter("c")
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(show-notes-on-second-screen: bottom, frozen-counters: (c,)),
)

#slide[
  First
  #speaker-note[#c.step()]
  #pause
  Second
]
