---
sidebar_position: 5
---

# Codly

[Codly](https://github.com/Dherse/codly) は、行番号、言語名、アイコン付きのコードブロックを作成します。このページはCodly 2.xについて説明しています。Codly 1.xは動作が異なるため、ページ末尾の [Codly 1.x](#codly-1x) を参照してください。

コードを1行ずつ表示するには `touying-raw` を使い、コードの行の間に、単独の行として `// pause` というコメントを書きます。Codlyはブロックをいつもどおりに装飾します。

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

`// meanwhile` も使えます。固定するものは何もなく、設定はTouyingなしの場合と同じ場所、つまり文書の先頭のテーマより前に書きます。Codly 2は設定をshowルールに保持するため、すべてのスライドに反映されます。Codly 2にはTypst 0.15が必要で、これはTouyingが必要とするバージョンでもあります。

## 知っておくと便利なこと

- 1つの `touying-raw` だけを囲むshowルール、たとえば `#[ #show: codly.number-set_(numbering: "<1>") #touying-raw(..) ]` はエラーになります。設定は文書の先頭に書いてください。

## Codly 1.x

Codly 1.xは設定を状態に保持し、Codly 2にはない `codly-init` と `codly(..)` を持ちます。これらは文書の先頭のテーマより前に書いてください。

```typst
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *
#show: codly-init.with()
#codly(languages: codly-languages)
```
