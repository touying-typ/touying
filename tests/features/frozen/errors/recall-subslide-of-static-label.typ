// A recall of a subslide of labelled content that is not animated has no element
// of that subslide to show, which is an error.
#import "/lib.typ": *
#import themes.simple: *
#show: simple-theme.with(aspect-ratio: "16-9")
#slide[#figure(rect(width: 1cm), caption: [Fig])<fig>]
#slide[#touying-recall(<fig>, subslides: 2)]
