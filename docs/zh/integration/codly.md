---
sidebar_position: 5
---

# Codly

[Codly](https://github.com/Dherse/codly) 用于制作带行号、语言名称和图标的代码块。本页介绍的是 Codly 2.x。Codly 1.x 的工作方式不同，参见页面末尾的 [Codly 1.x](#codly-1x)。

若要逐行显示代码，请使用 `touying-raw`，并在代码行之间用单独一行的注释 `// pause` 来分隔。Codly 照常为代码块设置样式：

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

`// meanwhile` 同样可用。无需冻结任何东西，设置也放在没有 touying 时你会放的地方：文档顶部、主题之前。Codly 2 把它的设置保存在 show 规则中，这些规则对每张幻灯片都有效。Codly 2 需要 Typst 0.15，而 touying 同样需要它。

## 注意事项

- 只包裹某一个 `touying-raw` 的 show 规则，如 `#[ #show: codly.number-set_(numbering: "<1>") #touying-raw(..) ]`，会报错。请把设置放在文档顶部。

## Codly 1.x

Codly 1.x 把它的设置保存在 state 中，并提供 `codly-init` 和 `codly(..)`，而 Codly 2 没有这两者。请把它们放在文档顶部、主题之前。

```typst
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *
#show: codly-init.with()
#codly(languages: codly-languages)
```