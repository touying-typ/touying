// The counters that touying freezes by default are frozen in a note as well. This
// file has to fail to compile with the message below, see `.github/scripts/frozen-errors.sh`.

#import "/lib.typ": *
#import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(show-only-notes: true),
)

#slide[
  First
  #speaker-note[#counter(footnote).update(5)]
  #pause
  Second
]
