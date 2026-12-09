---
sidebar_position: 5
---

# Codly

[Codly](https://github.com/Dherse/codly) makes code blocks with line numbers, language names and icons. This page is about Codly 2.x. Codly 1.x works differently, see [Codly 1.x](#codly-1x) at the end of the page.

To show the code line by line, use `touying-raw` with a comment `// pause` on its own line between the lines of code. Codly styles the block as usual:

````example
#import "@preview/touying:0.8.1": *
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

- A show rule that only wraps one `touying-raw`, like `#[ #show: codly.number-set_(numbering: "<1>") #touying-raw(..) ]`, errors. Put the settings at the top of the document.

## Codly 1.x

Codly 1.x keeps its settings in states and has `codly-init` and `codly(..)`, which Codly 2 does not have. Put them at the top of the document, before the theme.

```typst
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *
#show: codly-init.with()
#codly(languages: codly-languages)
```