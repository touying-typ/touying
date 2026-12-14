---
sidebar_position: 16
---

# Showybox

[showybox](https://github.com/Pablo-Gonzalez-Calderon/showybox-package) makes colourful boxes with titles, footers and shadows.

To use `#pause`, `#uncover` and `#only` inside the body of a box, wrap `showybox` once with `touying-reduce`:

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/showybox:2.0.4": showybox

#let showybox = touying-reduce.with(showybox)

#show: simple-theme.with(aspect-ratio: "16-9")

== Boxes

#showybox(title: "Note", footer: [Same box, same size])[
  First this. #pause
  Then this.
]
```
