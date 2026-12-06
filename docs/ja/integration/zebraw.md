---
sidebar_position: 20
---

# Zebraw

[Zebraw](https://github.com/hongjr03/typst-zebraw) は、行番号、縞模様の背景、ハイライト行でコードブロックを装飾します。

コードを1行ずつ表示するには `touying-raw` を使い、コードの行の間に、単独の行として `// pause` というコメントを書きます。Zebrawはブロックをいつもどおりに装飾します。

````example
#import "@preview/touying:0.8.0": *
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

`// meanwhile` も使えます。

## 知っておくと便利なこと

- Zebrawの設定は、上のように文書の先頭の `#show: zebraw.with(..)` に書いてください。1つの `touying-raw` だけを囲む `#[ #show: zebraw.with(..) #touying-raw(..) ]` は、コンパイルに失敗します。
