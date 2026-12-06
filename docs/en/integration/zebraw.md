---
sidebar_position: 21
---

# Zebraw

[Zebraw](https://github.com/hongjr03/typst-zebraw) styles code blocks with line numbers, striped backgrounds and highlighted lines.

To show the code line by line, use `touying-raw` with a comment `// pause` on its own line between the lines of code. Zebraw styles the block as usual:

````example
>>> #import "@preview/touying:0.8.0": *
>>> #import themes.simple: *
#import "@preview/zebraw:0.6.3": *

#show: zebraw.with(numbering: true, highlight-lines: (2,))
#show: simple-theme.with(aspect-ratio: "16-9")

== Animated Code

#touying-raw(lang: "python", ```
def greet(name):
// pause
    return f"Hello, {name}!"
// pause
print(greet("World"))
```)
````

`// meanwhile` works too. Nothing has to be frozen, because Zebraw reads its settings and does not count anything. A hidden line keeps its row, so the block does not grow, and the highlighted line keeps its background.

## Good to know

- Put the settings of Zebraw into a `#show: zebraw.with(..)` at the top of the document, as above. Around one `touying-raw` only, `#[ #show: zebraw.with(..) #touying-raw(..) ]` fails with `Unsupported mark touying-raw`. The minimal example is in `local/integration/zebraw/`.
- Plain code blocks need no `touying-raw`. They show as a whole, also with `#pause` before and after them.
- For code with language icons, see [Codly](./codly.md).
