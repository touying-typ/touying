---
sidebar_position: 5
---

# Codly

[Codly](https://github.com/Dherse/codly) makes code blocks with line numbers, language names and icons. This page is about Codly 2.x. Codly 1.x works differently, see [Codly 1.x](#codly-1x) at the end of the page.

To show the code line by line, use `touying-raw` with a comment `// pause` on its own line between the lines of code. Codly styles the block as usual:

````example
#import "@preview/touying:0.8.0": *
#import themes.simple: *
#import "@preview/codly:2.0.0" as codly
#import "@preview/codly-languages:0.1.10": codly-languages

#show: codly.lang-set_(languages: codly-languages)
#show raw.where(block: true): codly.new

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

`// meanwhile` works too. Nothing has to be frozen, and the settings go where you would put them without touying: at the top of the document, before the theme. Codly 2 keeps its settings in show rules, which reach every slide. Codly 2 needs Typst 0.15, which touying needs as well.

## Good to know

- A line that is hidden keeps its room, also at the end of the block, so the block does not grow when the line appears. Codly numbers the hidden lines too, so their numbers show before the lines do.
- A show rule that only wraps one `touying-raw`, like `#[ #show: codly.number-set_(numbering: "<1>") #touying-raw(..) ]`, fails with `Unsupported mark touying-raw`. Put the settings at the top of the document. For a plain code block, such a scoped rule works. The minimal example is in `local/integration/codly/`.
- The settings were checked on the first and on later slides, after a `#pause`, after a `#pagebreak()`, after a section slide, inside `touying-raw` and with `handout: true`.

## Codly 1.x

Codly 1.x keeps its settings in states and has `codly-init` and `codly(..)`, which Codly 2 does not have. Put them at the top of the document, before the theme. The `preamble` of touying is not needed:

```typst
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *
#show: codly-init.with()
#codly(languages: codly-languages)
```

This was checked for the first and later slides, after a `#pagebreak()`, after a section slide, inside `touying-raw`, with `handout: true`, and with `codly-offset`, `codly-reset`, `codly-range` and `local(..)`. A preamble with the same settings gave the same pages. Everything above about `touying-raw` and empty lines at the end of a block holds for 1.x as well.

One case goes wrong. A settings call after a code block, on a slide with a `#pause`, like `#codly(number-format: none)`, leaks into the earlier blocks of the same slide on the later subslides: they show the new setting. A preamble does not help. Write the call before the first block, or at the top of the document, or use `local(..)[..]` for one block. The minimal example is in `local/integration/codly/`.
