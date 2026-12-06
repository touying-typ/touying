---
sidebar_position: 15
---

# Note-me

[note-me](https://github.com/FlandiaYingman/note-me) makes alerts like `#note`, `#tip`, `#important`, `#warning` and `#caution`.

It needs no wrapper and no frozen counter. Its body is ordinary content, so `#pause`, `#uncover` and `#only` work inside an alert:

```example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#import "@preview/note-me:0.6.0": *

#show: simple-theme.with(aspect-ratio: "16-9")

== Alerts

#note[First this. #pause Then this.]

#pause

#warning[Careful here.]
```

## Good to know

- Wrapping an alert with `touying-reduce.with(note)` works too, but it does nothing that is not already there.
