#import "/lib.typ": *
#import themes.university: *

#show: university-theme.with(
  aspect-ratio: "16-9",
  config-common(new-section-slide-fn: new-section-slide.with(hanging: false)),
)
#set heading(numbering: "1.")

// The explicit opt-out preserves the original alignment under the number.
= A long and fairly ordinary heading with enough words to wrap
== Body
Body content.
