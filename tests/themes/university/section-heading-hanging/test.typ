#import "/lib.typ": *
#import themes.university: *

#show: university-theme.with(aspect-ratio: "16-9")
#set heading(numbering: "1.")

// The first lines of wrapped headings keep the same baseline as the inline number,
// and the continuations align with the title (not the number).
= A long and fairly ordinary heading with enough words to wrap
== Body
Body content.

= Before #text(size: 2em)[large] after
== Body
Body content.

// Choosing the short version must still use the original heading counter.
= Fits #short-heading[Fallback]
== Body
Body content.

= This long title must be replaced with the short heading because there are many words #short-heading[Overflow]
== Body
Body content.

#set heading(numbering: none)
= A fairly ordinary unnumbered heading with enough words to wrap
== Body
Body content.
