// Codly 2 keeps its settings in show rules, which go at the top of the document,
// before the theme. `touying-raw` shows the code line by line.
#import "/lib.typ": *
#import themes.simple: *
#import "@preview/codly:2.0.0" as codly
#import "@preview/codly-languages:0.1.10": codly-languages

#show: codly.lang-set_(languages: codly-languages)
#show raw.where(block: true): codly.new

#show: simple-theme.with(aspect-ratio: "16-9")

== First slide

```rust
pub fn main() {
  println!("Hello, world!");
}
```

== Animated code

#touying-raw(lang: "python", ```
def greet(name):
// pause
    return f"Hello, {name}!"
// pause
print(greet("World"))
```)
