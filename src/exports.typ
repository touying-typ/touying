//metadata emitters
#import "core/animation.typ": (
  alternatives, alternatives-cases, alternatives-fn, alternatives-match,
  animate, animate-hidden, animate-removed, effect, handout-only, item-by-item,
  item-by-item-fn, item-by-item-functions, jump, meanwhile, measure, only,
  pause, presentation-only, slides-only, swap, touying-fn-wrapper,
  touying-render, touying-slide-wrapper, uncover,
)
#import "core/blocks.typ": (
  alert, lr-navigation, short-heading, speaker-note, touying-diagram,
  touying-equation, touying-fn-wrapper-raw, touying-mitex, touying-raw,
  touying-reduce, touying-reducer,
)
#import "core/waypoints.typ": (
  from-wp, get-first, get-last, next-wp, not-wp, prev-wp, until-wp, waypoint,
)
// rendering logic: for article-mode and slides-mode: rely on parser.typ for parsing the metadata
#import "core/article.typ": (
  article-keep-layout, article-linearize, article-only, article-text,
  graphic-marker, graphic-marker-of,
)
#import "core/slides.typ": (
  empty-slide, slide, touying-notes, touying-recall, touying-slide,
)
#import "core/frozen.typ": (
  touying-here, touying-notify-contextual-update, touying-select-real,
)
//configs
#import "configs.typ": (
  appendix, config-article, config-colors, config-common, config-frontend, config-info,
  config-methods, config-page, config-store, default-config, touying-get-config,
  touying-set-config,
)
//entrypoint
#import "entrypoint.typ": touying-slides
//other
#import "utils.typ"
#import "magic.typ"
#import "pdfpc.typ"
#import "components.typ": cols, lazy-h, lazy-layout, lazy-v, side-by-side
#import "components.typ"

#import "extern.typ": touying-disable-warnings, touying-enable-warnings
