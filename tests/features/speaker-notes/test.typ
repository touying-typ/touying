#import "/lib.typ": *
#import themes.simple: *

#show: simple-theme.with(config-common(show-notes-on-second-screen: right))

= Speaker Notes Tests

== Basic Speaker Notes

This slide contains speaker notes that won't be visible in normal presentation mode.

#speaker-note[
  + This is the first speaker note point #pause
  + Remember to explain the concept clearly
  + Don't forget to mention the example
]

Regular slide content continues here.

== Multiple Speaker Notes

First paragraph of content.

#speaker-note[
  First set of speaker notes for this section.
]

Second paragraph with more information.

#speaker-note[
  + Additional notes for the second part
  + Key points to emphasize
  + Transition to next slide
]

== Speaker Notes with Animation

Content before animation.

#pause

#speaker-note[
  Explain what happens after the pause.
]

Content after animation pause.

#meanwhile

Meanwhile content with its own speaker notes.

#speaker-note[
  Notes specific to the meanwhile content.
]

// The scenarios below are an appendix only to keep the total slide number (the
// `n` in the footer's `i / n`) at the count of the scenario above. Without it,
// merging the scenarios would change the footer of every slide above.
#show: appendix

= Speaker Note After Slide

== Basic: slide followed by speaker-note

#slide[Slide content here]

#speaker-note[
  This note should attach to the previous slide, not create a new one.
]

== Pause: slide with pause followed by speaker-note

#slide[
  Before pause

  #pause

  After pause
]

#speaker-note[
  Notes for the slide with pause.
]

== Multiple: slide followed by multiple speaker-notes

#slide[Multiple notes test]

#speaker-note[First note]
#speaker-note[Second note]

== Normal: inline speaker-note still works

Normal content with inline note.

#speaker-note[This is an inline note on a normal slide.]

More content here.

#touying-set-config(
  config-common(receive-body-for-new-section-slide-fn: false),
  [
    #set heading(numbering: "1.")

    // Outline only this scenario: the headings before the marker belong to the
    // scenarios above and would overflow the slide.
    #slide[
      #metadata(none)<speaker-note-after-section-slide>
      #outline(
        target: selector(heading).after(<speaker-note-after-section-slide>),
      )
    ]
    #speaker-note[During Outline \ more stuff \ even more stuff]

    = First Section

    #speaker-note[Notes for the first section slide]

    == Slide One

    Content on slide one.

    = Second Section

    #speaker-note[Notes for the second section]
    #speaker-note[Additional notes for second section]

    == Slide Two

    Content on slide two.
  ],
)
