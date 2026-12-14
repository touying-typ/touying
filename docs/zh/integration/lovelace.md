---
sidebar_position: 12
---

# Lovelace

[Lovelace](https://github.com/andreasKroepelin/lovelace) 用嵌套列表书写伪代码。每个列表项是一行，嵌套层级即缩进，关键字由你自己决定。

若要逐行显示，把 `pseudocode-list` 交给 reducer。之后你照常书写列表，并在想要停顿的地方放上 `#pause`。尚未出现的行会被省略：

```example
#import "@preview/touying:0.8.1": *
#import themes.simple: *
#import "@preview/lovelace:0.3.1": *

#let lovelace-pseudocode-list = touying-reducer.with(
  reduce: (..args) => pseudocode-list(..args.named(), args.pos().join()),
  cover: _ => none,
)

#show: simple-theme.with(aspect-ratio: "16-9")

== Pseudocode

#lovelace-pseudocode-list(line-numbering: "1.")[
  + do something
  #pause
  + *while* still something to do
    + do even more
    #pause
    + and more
  #pause
  + *end*
]
```

随着各行出现，列表向下增长，第一行不会移动。`pseudocode-list` 的选项（如 `line-numbering`）写在调用中。

## 注意事项

- 用 `line-label` 给某一行加标签会报错 "label occurs multiple times"，因为每个子幻灯片都会重新绘制这一行。Lovelace 把标签保存在它自己的值中，touying 无法对其重命名。参见下面的“引用某一行”。

## 引用某一行

写一个小函数，在最后一个子幻灯片之前给 `line-label` 换一个名字，使标签只出现一次。它通过 `touying-fn-wrapper` 获取幻灯片的 `self`：

```typst
#let step-label(name) = touying-fn-wrapper(
  (self: none, name) => line-label(
    if self.subslide == self.at("repeat", default: self.subslide) { name } else {
      label(str(name) + ":touying-subslide-" + str(self.subslide))
    },
  ),
  name,
)

#lovelace-pseudocode-list[
  + do something #step-label(<first>)
  #pause
  + do more
]

See line @first.
```

`@first` 会在最后一个子幻灯片上找到这一行。
