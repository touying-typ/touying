---
sidebar_position: 20
---

# Zebraw

[Zebraw](https://github.com/hongjr03/typst-zebraw) 为代码块提供行号、条纹背景和高亮行等样式。

若要逐行显示代码，请使用 `touying-raw`，并在代码行之间用单独一行的注释 `// pause` 来分隔。Zebraw 照常为代码块设置样式：

````example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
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

`// meanwhile` 同样可用。

## 注意事项

- 请像上面那样，把 Zebraw 的设置放在文档顶部的 `#show: zebraw.with(..)` 中。只在某一个 `touying-raw` 外面使用 `#[ #show: zebraw.with(..) #touying-raw(..) ]` 会编译失败。
