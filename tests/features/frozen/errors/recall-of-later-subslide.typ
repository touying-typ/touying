// The same holds for the subslides of one slide: the figure starts on the second
// subslide, so its copy is on a page that comes after the first one, which holds
// the recall. This is an error with the message below, see
// `.github/scripts/frozen-errors.sh`.
#import "/lib.typ": *
#import themes.simple: *
#show: simple-theme.with(
  aspect-ratio: "16-9",
  config-common(new-section-slide-fn: none),
)
#slide[
  Before
  #pause
  #figure([Body #pause more], caption: [Later]) <later>
  #touying-recall(<later>, subslides: 1)
]
