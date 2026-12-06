// A Theorion counter that takes its levels from the headings must give the same
// numbers on every subslide, also when a section has no number and when the title
// of a slide holds a numbered figure and a block equation, which the title must
// count once, not once for every subslide or for the copy of the title that the
// dry run makes. Every slide prints the equation and figure counters where its
// body starts, behind its own title. Plain Typst with Theorion gives these
// numbers: a theorem counter that restarts at every heading of level 1 (the
// inherited level) and also at an unnumbered heading of that level, a heading
// counter that does not step for an unnumbered heading, and each element once.
//
// Pages 1 and 2, slide "1.1 First", subslide 1 and 2: "equations 0, images 0";
//   "Theorem 1.1 A" on both, and "Theorem 1.2 B" on page 2 only.
// Pages 3 and 4, slide "Unnumbered slide" under the section without number: the
//   theorem counter restarted, "Theorem 1.1 A" on page 3, plus "Theorem 1.2 B" on
//   page 4; "equations 0, images 0".
// Pages 5 and 6, slide "2.1 Second" with "Figure 1: In the title" and the
//   equation y (1) in its title, on both pages: "equations 1, images 1" (the
//   title counted once on both subslides), "Theorem 2.1 A" on both and "Theorem
//   2.2 B" on page 6 only.
// Pages 7 and 8, slide "2.2 Third": "equations 1, images 1" (the same as after
//   the title above, nothing is counted twice), "Theorem 2.3 A" on both, and
//   "Theorem 2.4 B" on page 8 only: the theorems of the slide before are counted
//   once, however many subslides it has.

#import "/lib.typ": *
#import themes.simple: *
#import "@preview/theorion:0.6.0": *
#import cosmos.clouds: *

#show: show-theorion
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(
    frozen-counters: (theorem-counter,),
    new-section-slide-fn: none,
  ),
)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)")
#set text(size: 16pt)

#let counts = context [equations #counter(math.equation).get().first(), images #counter(figure.where(kind: image)).get().first()]

= One

== First
#set-inherited-levels(1)
#counts
#theorem[A] #pause #theorem[B]

#set heading(numbering: none)

= Unnumbered

== Unnumbered slide
#counts
#theorem[A] #pause #theorem[B]

#set heading(numbering: "1.1")

= Two

== Second #figure(rect(width: 1cm, height: 3mm), caption: [In the title]) $ y $
#counts
#theorem[A] #pause #theorem[B]

== Third
#counts
#theorem[A] #pause #theorem[B]
