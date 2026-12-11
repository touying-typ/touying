#import "pdfpc.typ"
#import "utils.typ"
#import "magic.typ"
#import "extern.typ"
#import "core/parser.typ"
#import "core/slides.typ": slide, touying-notes, touying-slide
#import "core/animation.typ": touying-slide-wrapper
#import "core/blocks.typ": _raw-mark

#let _default = metadata((kind: "touying-default"))

#let _get-dict-without-default(dict) = {
  let new-dict = (:)
  for (key, value) in dict.pairs() {
    if value != _default {
      new-dict.insert(key, value)
    }
  }
  return new-dict
}

/// Store theme-specific private data in the presentation context.
///
/// Use this in your theme's `#show: my-theme.with(...)` to pass arbitrary key-value pairs that your theme needs internally. The stored values are accessible via `self.store.<key>` inside any theme function.
///
/// This also registers your theme's config to be readable by `touying-get-config`.
///
/// Example:
///
/// ```typst
/// config-store(
///   header-height: 2em,
///   show-logo: true,
/// )
/// ```
///
/// - args (arguments): Named key-value pairs to store in `self.store`.
///
/// -> dictionary
#let config-store(..args) = {
  assert(args.pos().len() == 0, message: "Unexpected positional arguments.")
  return (store: args.named())
}


#let _default-frozen-states = (
  // ctheorems 1.x: deprecated, supported until v0.9.0
  state("thm", (
    "counters": ("heading": ()),
    "latest": (),
  )),
  // ctheorems 2.x. `thm-stored` is not set to a value on a later subslide but
  // loses what the previous subslide added, see `_append-only-keys` in
  // `src/core/frozen.typ`.
  state("thm-counters", (:)),
  state("thm-stored", ()),
  state("thm-qed-done", ()),
)

#let _default-frozen-counters = (
  counter(heading),
  counter(math.equation),
  counter(figure.where(kind: table)),
  counter(figure.where(kind: image)),
  counter(footnote),
)

#let _default-preamble = self => {
  context {
    let marks = query(<touying-temporary-mark>)
    if marks.len() > 0 {
      let page-num = marks.at(0).location().page()
      let slides = query(selector(heading).before(marks.at(0).location()))
      let slide-name = if slides.len() > 0 {
        slides.last().body.at("text", default: "")
      } else {
        ""
      }
      let kind = marks.at(0).value.kind
      let fn = if "fn" in marks.at(0).value { marks.at(0).value.fn } else {
        none
      }
      let warning-msg = parser.unsupported-mark-message(
        kind,
        fn,
        "page " + str(page-num) + " in section '" + str(slide-name) + "'",
      )
      if self.at("enable-mark-warning", default: true) {
        panic(warning-msg)
      } else {
        extern.warning(warning-msg)
      }
    }
  }
  if self.at("enable-pdfpc", default: true) {
    context pdfpc.pdfpc-file(here())
  }
}

#let _default-page-preamble = self => {
  if self.at("reset-page-counter-to-slide-counter", default: true) {
    context counter(page).update(calc.max(1, utils.slide-counter.get().first()))
  }
  if self.at("enable-pdfpc", default: true) {
    context [
      #metadata((t: "NewSlide")) <pdfpc>
      #metadata((t: "Idx", v: here().page() - 1)) <pdfpc>
      #metadata((t: "Overlay", v: self.subslide - 1)) <pdfpc>
      #metadata((
        t: "LogicalSlide",
        v: calc.max(1, utils.slide-counter.get().first()),
      )) <pdfpc>
    ]
  }
}


/// The common configurations of the slides.
///
/// - breakable (bool): Whether to allow slide content to overflow to the next page. When `true` (default), content that exceeds the slide height will automatically create new pages. When `false`, content is constrained to a single page using a non-breakable block, which is useful for ensuring a strict one-to-one mapping between source slides and output pages in agentic workflows. Default is `true`.
///
/// - clip (bool): Whether to clip overflowing slide content when `breakable` is `false`. When `true`, content that exceeds the slide height will be visually truncated. When `false`, overflowing content remains visible but does not create new pages. Only takes effect when `breakable` is `false`. Default is `false`.
///
/// - detect-overflow (auto, bool): Whether to detect and warn on slide content overflow. When enabled, a layout measurement is performed and a warning is emitted if the content height exceeds the available slide height, which is useful for catching overflow early in agentic workflows without aborting compilation. `auto` means enabled when `breakable` is false.
///
/// - handout (bool): Whether to enable the handout mode. By default, it retains only the last subslide of each slide, but this can be overridden via `handout-subslides`. Default is `false`.
///
/// - handout-subslides (none, int, array, str, label, dictionary): The subslides to include in handout mode. Accepts the same format as `visible-subslides` (e.g. `2`, `(1, 3)`, `"2-"`, `"1, 3-5"`), or a waypoint label (its last subslide) or waypoint marker (a range marker keeps every subslide it spans), and additionally `"waypoints"`, which selects the last subslide of every waypoint. When `none`, the last subslide is used (default behavior). Default is `none`.
///
/// - slide-level (int): The level of the slides. Default is `2`, which means the level 1 and 2 headings will be treated as slides.
///
/// - slide-fn (function): The function to create a new slide.
///
/// - new-section-slide-fn (function): The function to create a new slide for a new section. Default is `none`.
///
/// - new-subsection-slide-fn (function): The function to create a new slide for a new subsection. Default is `none`.
///
/// - new-subsubsection-slide-fn (function): The function to create a new slide for a new subsubsection. Default is `none`.
///
/// - new-subsubsubsection-slide-fn (function): The function to create a new slide for a new subsubsubsection. Default is `none`.
///
/// - receive-body-for-new-section-slide-fn (bool): Whether to receive the body for the new section slide function. Default is `false`.
///
/// - receive-body-for-new-subsection-slide-fn (bool): Whether to receive the body for the new subsection slide function. Default is `false`.
///
/// - receive-body-for-new-subsubsection-slide-fn (bool): Whether to receive the body for the new subsubsection slide function. Default is `false`.
///
/// - receive-body-for-new-subsubsubsection-slide-fn (bool): Whether to receive the body for the new subsubsubsection slide function. Default is `false`.
///
/// - show-strong-with-alert (bool): Whether to show strong with alert. Default is `true`.
///
/// - datetime-format (auto, str): The format of the datetime. Default is `auto`.
///
/// - appendix (bool): Is touying in the appendix mode. The last-slide-counter will be frozen in the appendix mode. Default is `false`.
///
/// - freeze-slide-counter (bool): Whether to freeze the slide counter. Default is `false`.
///
/// - zero-margin-header (bool): Whether to show the full header (with negative padding). Default is `true`.
///
/// - zero-margin-footer (bool): Whether to show the full footer (with negative padding). Default is `true`.
///
/// - auto-offset-for-heading (bool): Whether to add an offset relative to slide-level for headings. Default is `false`.
///
/// - enable-pdfpc (bool): Whether to add `<pdfpc-file>` label for querying. Default is `true`.
///
///   You can export the .pdfpc file directly using: `typst eval --in ./example.typ 'query(<pdfpc-file>).first().value' > ./example.pdfpc`
///
/// - enable-mark-warning (bool): Whether to enable the mark warning. Default is `true`.
///
/// - reset-page-counter-to-slide-counter (bool): Whether to reset the page counter to the slide counter. Default is `true`.
///
/// - show-only-notes (bool): Whether to show the speaker notes as the main content with the slide shown as a small thumbnail in the top right corner. Default is `false`.
///
///   This is similar to LaTeX Beamer's `\setbeameroption{show only notes}`. It is useful for using speaker notes with presentation tools that let you load two PDFs and synchronize them, one to display on the main screen and one on the auxiliary screen.
///
/// - notes-fn (function): The function rendering the speaker-note panel, used both on a second screen and in `show-only-notes` mode. It receives `(self: none, note: none, slide-preview: none)` and returns content. Default is `touying-notes`; a theme overrides it the same way it overrides `slide-fn`. See `touying-notes` for what a theme gets to style.
///
/// - show-notes-on-second-screen (none, alignment): Whether to show the speaker notes on the second screen. Default is `none`.
///
///   Currently, the alignment can be `none`, `bottom`, and `right`.
///
/// - horizontal-line-to-pagebreak (bool): Whether to convert horizontal lines to page breaks. Default is `true`.
///
///   You can use markdown-like syntax `---` to divide slides.
///
/// - reset-footnote-number-per-slide (bool): Whether to restart the footnote numbering at 1 on every slide (done at the start of the first page of the slide, before its header). When `false` the numbering continues across slides. The numbering stays the same across the subslides of one slide either way, because `counter(footnote)` is one of the default frozen counters. Default is `true`.
///
/// - footnote-style (auto, function): Customizes how footnote markers are displayed, i.e. the function you would otherwise pass to `show footnote: ..`. Default is `auto`, which uses Typst's own default marker rendering.
///
///   A footnote covered by `#pause` must not create a real footnote (its entry would leak below the separator before the pause reveals it), so touying draws a placeholder marker to reserve the same width instead. `show footnote: set super(..)` does not currently affect Typst's footnote marker rendering, and a raw `show footnote: it => ..` rule would only be reflected on real, revealed footnotes - not on touying's placeholder. Set this option instead so both stay visually consistent; touying installs it as `show footnote: footnote-style` and also uses it to draw the placeholder.
///
/// - nontight-list-enum-and-terms (bool): Whether to make `tight` argument always be `false` for list, enum, and terms. Default is `false`.
///
/// - align-list-marker-with-baseline (bool): Whether to align the list marker with the baseline. Default is `false`.
///
/// - align-enum-marker-with-baseline (bool): Whether to align the enum marker with the baseline. Default is `false`. It will only work when the enum item has a number like `1.`.
///
/// - scale-list-items (none, float): Whether to scale the list items recursively. For example, `scale-list-items: 0.8` will scale the list items by 0.8. Default is `none`.
///
/// - enable-frozen-states-and-counters (bool): Whether to enable the frozen states and counters. A frozen counter or state starts every later subslide of a slide from the value the slide began with, whatever the slide changes it to, so it is useful for equations, figures, and theorems. What the code of a slide shows is replayed as written. A change written inside a `context` block is not seen unless it is announced with `touying-notify-contextual-update`, but the equations, figures, footnotes and headings that it makes are counted. Default is `true`.
///
/// - show-hide-set-list-marker-none (bool): Whether to set the list marker to none for hide function. Default is `true`.
///
/// - show-bibliography-as-footnote (bool): Whether to show the bibliography as footnote. Default is `false`.
///
/// - frozen-states (array): The frozen states for the frozen states and counters, whatever they hold, like `(state("log", ""),)`. Default is `()`.
///
/// - default-frozen-states (array): The default frozen states for the frozen states and counters. Default is the states of the `ctheorems` package (1.x and 2.x).
///
/// - frozen-counters (array): The frozen counters for the frozen states and counters. You can pass some counters like `(counter(math.equation),)`. Default is `()`.
///
/// - default-frozen-counters (array): The default frozen counters for the frozen states and counters. The default value is `(counter(heading), counter(math.equation), counter(figure.where(kind: table)), counter(figure.where(kind: image)), counter(footnote))`.
///
/// - label-only-on-last-subslide (array): Element functions whose label is attached only on a slide's last subslide, for content that is not animated. A slide body is parsed once per subslide, so without this a labelled element emits its label on every rendered page and `#ref` to it becomes ambiguous. Content that is animated inside, with a `#pause` or the like is always treated so: its label is on the last subslide, and on the subslides before it the label is renamed to `<label:touying-subslide-N>` for the subslide N, so that `touying-recall(<label>, subslides: N)` can show what the slide had there, with the numbers it had. Useful for referencing equations, figures, footnotes, code blocks and theorems that span several subslides. Default is `(figure, math.equation, heading, footnote, context)`, where `context` stands for the element function of a `context` expression, which is what a reducer that is not animated returns. Wrap a figure around other content to also get the effect. (see https://typst.app/docs/reference/model/ref/ on why)
///
/// - outline-only-on-last-subslide (bool): Whether an `outline` placed in a slide lists only the elements of an animated slide's last subslide. A slide is laid out once per subslide, so `outline(target: figure)` otherwise lists every figure, table, equation or theorem once per subslide. Works for any `target`, also in `components.adaptive-columns` and in Theorion's lists. The pages of `touying-recall` and all but the last page of a handout are copies too. Not limited: `query`, a `target` with a `.before` or `.after` of its own, and outlines outside the slides such as one in a header. A `show outline` rule inside a slide that builds its own list from `query(it.target)` must come before the slides, and a rule that matches on `target` no longer matches. Default is `true`.
///
/// - preamble (function): The function (or content) to run once, before the first slide of the presentation. Default is `none`.
///
/// - default-preamble (function): The default preamble, run once before the first slide together with `preamble`. Default is a function to check the mark warning and add pdfpc file.
///
/// - slide-preamble (function): The function (or content) to run at the start of every slide, on its first subslide, after `preamble`, `default-preamble` and the content a deferred config change collected in front of the slide. Default is `none`.
///
/// - default-slide-preamble (function): The default preamble for each slide, run right after `slide-preamble`. Default is `none`.
///
/// - subslide-preamble (function): The function to run before each subslide. After the slide-preambles. Default is `none`.
///
/// - default-subslide-preamble (function): The default preamble for each subslide. Default is `none`.
///
/// - page-preamble (function): The function to run before each page in the header. Default is `none`.
///
/// - default-page-preamble (function): The default preamble for each page. Default is a function to reset the page counter to the slide counter.
///
/// - default-composer (auto, function, array): The default composer for slides. It is used when the `composer` argument of the `slide` function is `auto`. Default is `auto`, which falls back to using `cols.with(lazy-layout: false)`.
///
///   For example, `config-common(default-composer: cols.with(lazy-layout: false, gutter: 2em))` sets the default gutter between columns to `2em` for all slides.
///
/// - article-mode (bool): Whether to enable the article mode. In article mode, the content will flow continuously without page breaks between slides, and some slide-specific features will be disabled. Default is `false`. Rather than using this flag, use the export-mode flag instead.
///
/// - export-mode (str): The export mode for the presentation. It can be `slides`, `article`, `presentation`, `handout`. Default is `slides`. In case of `slides` the `handout`-flag determines whether to render a presentation or a handout.
///
/// - frontend (none, dictionary): An export frontend that replaces the pages of the slides in a compilation it applies to, for example the one of the `touying-html` package. Everywhere else the slides are laid out as pages. A frontend is a dictionary with:
///
///   - `select: () => bool`, called inside a `context`: whether the frontend renders this compilation.
///   - `emit-page: (self: none, page: (:), dry-run: none, body) => content`: makes one page of a slide, once for each subslide. `page` has the arguments that `set page` would get. `dry-run` is hidden content that has to be laid out after the page, and `body` is the content of the page. The core steps `utils.unit-counter` after each call, not the frontend, so that `utils.get-page-resolver()` can say which page a location is on, where `location().page()` would say 1 inside a frame.
///   - `wrap: (self: none, body) => content`: turns what the slides made into the document. `self` is the config with the frontend's own `config` merged in, and `self.emit-page` is set in it, which is how code can tell that a frontend renders.
///   - `config` (optional): settings that hold only while the frontend renders, as a dictionary, or as a function from the config that the user gave, without the defaults, to such a dictionary. The function can fail on a setting that the frontend cannot do.
///   - `page-link: number => destination` (inside what `config` gives, optional): where a link to the page (or unit) with that number goes, for `lr-navigation`, which links to `(page: number)` where a frontend has no such thing as a page destination. The number is the one that `utils.get-page-resolver()` gives.
///
///   Default is `none`.
///
/// - article-theme (theme): The theme to use when rendering in article mode. Can be an arbitrary theme but whether it works correctly is not guaranteed. Default is `auto`, in which case we use touying's builtin article theme.
///
/// -> dictionary
#let config-common(
  breakable: _default,
  clip: _default,
  detect-overflow: _default,
  handout: _default,
  handout-subslides: _default,
  slide-level: _default,
  slide-fn: _default,
  new-section-slide-fn: _default,
  new-subsection-slide-fn: _default,
  new-subsubsection-slide-fn: _default,
  new-subsubsubsection-slide-fn: _default,
  receive-body-for-new-section-slide-fn: _default,
  receive-body-for-new-subsection-slide-fn: _default,
  receive-body-for-new-subsubsection-slide-fn: _default,
  receive-body-for-new-subsubsubsection-slide-fn: _default,
  show-strong-with-alert: _default,
  datetime-format: _default,
  appendix: _default,
  freeze-slide-counter: _default,
  zero-margin-header: _default,
  zero-margin-footer: _default,
  auto-offset-for-heading: _default,
  enable-pdfpc: _default,
  enable-mark-warning: _default,
  reset-page-counter-to-slide-counter: _default,
  // some black magics for better slides writing,
  // maybe will be deprecated in the future
  enable-frozen-states-and-counters: _default,
  frozen-states: _default,
  default-frozen-states: _default,
  frozen-counters: _default,
  default-frozen-counters: _default,
  label-only-on-last-subslide: _default,
  outline-only-on-last-subslide: _default,
  preamble: _default,
  default-preamble: _default,
  slide-preamble: _default,
  default-slide-preamble: _default,
  subslide-preamble: _default,
  default-subslide-preamble: _default,
  page-preamble: _default,
  default-page-preamble: _default,
  show-only-notes: _default,
  notes-fn: _default,
  show-notes-on-second-screen: _default,
  horizontal-line-to-pagebreak: _default,
  reset-footnote-number-per-slide: _default,
  footnote-style: _default,
  nontight-list-enum-and-terms: _default,
  align-list-marker-with-baseline: _default,
  align-enum-marker-with-baseline: _default,
  scale-list-items: _default,
  show-hide-set-list-marker-none: _default,
  show-bibliography-as-footnote: _default,
  default-composer: _default,
  article-mode: _default,
  export-mode: _default,
  frontend: _default,
  article-theme: _default,
  ..args,
) = {
  assert(args.pos().len() == 0, message: "Unexpected positional arguments.")
  return (
    _get-dict-without-default((
      breakable: breakable,
      clip: clip,
      detect-overflow: detect-overflow,
      handout: handout,
      handout-subslides: handout-subslides,
      slide-level: slide-level,
      slide-fn: slide-fn,
      new-section-slide-fn: new-section-slide-fn,
      new-subsection-slide-fn: new-subsection-slide-fn,
      new-subsubsection-slide-fn: new-subsubsection-slide-fn,
      new-subsubsubsection-slide-fn: new-subsubsubsection-slide-fn,
      receive-body-for-new-section-slide-fn: receive-body-for-new-section-slide-fn,
      receive-body-for-new-subsection-slide-fn: receive-body-for-new-subsection-slide-fn,
      receive-body-for-new-subsubsection-slide-fn: receive-body-for-new-subsubsection-slide-fn,
      receive-body-for-new-subsubsubsection-slide-fn: receive-body-for-new-subsubsubsection-slide-fn,
      show-strong-with-alert: show-strong-with-alert,
      datetime-format: datetime-format,
      appendix: appendix,
      freeze-slide-counter: freeze-slide-counter,
      zero-margin-header: zero-margin-header,
      zero-margin-footer: zero-margin-footer,
      auto-offset-for-heading: auto-offset-for-heading,
      enable-pdfpc: enable-pdfpc,
      enable-mark-warning: enable-mark-warning,
      reset-page-counter-to-slide-counter: reset-page-counter-to-slide-counter,
      enable-frozen-states-and-counters: enable-frozen-states-and-counters,
      frozen-states: frozen-states,
      frozen-counters: frozen-counters,
      default-frozen-states: default-frozen-states,
      default-frozen-counters: default-frozen-counters,
      label-only-on-last-subslide: label-only-on-last-subslide,
      outline-only-on-last-subslide: outline-only-on-last-subslide,
      preamble: preamble,
      default-preamble: default-preamble,
      slide-preamble: slide-preamble,
      default-slide-preamble: default-slide-preamble,
      subslide-preamble: subslide-preamble,
      default-subslide-preamble: default-subslide-preamble,
      page-preamble: page-preamble,
      default-page-preamble: default-page-preamble,
      show-only-notes: show-only-notes,
      notes-fn: notes-fn,
      show-notes-on-second-screen: show-notes-on-second-screen,
      horizontal-line-to-pagebreak: horizontal-line-to-pagebreak,
      reset-footnote-number-per-slide: reset-footnote-number-per-slide,
      footnote-style: footnote-style,
      nontight-list-enum-and-terms: nontight-list-enum-and-terms,
      align-list-marker-with-baseline: align-list-marker-with-baseline,
      align-enum-marker-with-baseline: align-enum-marker-with-baseline,
      scale-list-items: scale-list-items,
      show-hide-set-list-marker-none: show-hide-set-list-marker-none,
      show-bibliography-as-footnote: show-bibliography-as-footnote,
      default-composer: default-composer,
      article-mode: article-mode,
      export-mode: export-mode,
      frontend: frontend,
      article-theme: article-theme,
    ))
      + args.named()
  )
}


#let _default-init(self: none, body) = {
  body
}

#let _default-cover = utils.hiding-cover

#let _default-alert = utils.method-wrapper(text.with(weight: "bold"))

/// What the slides are laid out as: the frontend of the output. Touying itself has the one that it
/// has always had, `"paged"`, which is pages, and takes no settings; the function is here so that
/// a deck reads the same with every frontend. This one fails for anything but `"paged"`, which is
/// how a deck that forgot the package of its frontend is told. A package that makes another output
/// (the one for HTML) has a `config-frontend` of its own, which takes the name of its frontend as
/// the first, positional argument and the settings of it (`config-frontend("html", transition:
/// "push")`), and the settings alone for a slide. It stands in for this one where it is imported
/// after it.
/// See the `frontend` of [`config-common`](../config-common) for what a frontend is made of.
///
/// - frontend (str): The frontend, as the one positional argument. Only `"paged"` here.
///
/// -> dictionary
#let config-frontend(..args) = {
  assert(
    args.pos() == ("paged",) and args.named().len() == 0,
    message: "Touying itself only has the frontend \"paged\", as `config-frontend(\"paged\")`, and no settings. Any other frontend comes with a package that has a `config-frontend` of its own, which has to be imported after the theme (the theme brings this one again).",
  )
  (:)
}

/// The configuration of the methods.
///
/// - init (function): The function to initialize the presentation. It should be `(self: none, body) => { .. }`.
///
/// - cover (function): The function to cover content. The default value is `utils.method-wrapper(hide)` function.
///
///   You can configure it with `cover: utils.alpha-changing-cover` to use a transparent cover effect.
///
/// - uncover (function): The function to uncover content. The default value is `utils.uncover` function.
///
/// - only (function): The function to show only the content. The default value is `utils.only` function.
///
/// - effect (function): The function to add effect to the content. The default value is `utils.effect`.
///
/// - alternatives-match (function): The function to match alternatives. The default value is `utils.alternatives-match` function.
///
/// - alternatives (function): The function to show alternatives. The default value is `utils.alternatives` function.
///
/// - alternatives-fn (function): The function to show alternatives with a function. The default value is `utils.alternatives-fn` function.
///
/// - alternatives-cases (function): The function to show alternatives with cases. The default value is `utils.alternatives-cases` function.
///
/// - item-by-item (function): The function to show items one by one. The default value is `utils.item-by-item` function.
///
/// - item-by-item-fn (function): The function to show items one by one with a function. The default value is `utils.item-by-item-fn` function.
///
/// - animate (function): The function to animate between contents. The default value is `utils.animate` function.
///
/// - animate-hidden (function): The function to animate between contents that stay in the layout, hidden. The default value is `utils.animate-hidden` function.
///
/// - animate-removed (function): The function to animate between contents that leave the layout. The default value is `utils.animate-removed` function.
///
/// - alert (function): The function to alert the content. The default value is `utils.method-wrapper(text.with(weight: "bold"))` function.
///
/// - convert-label-to-short-heading (none, auto, function): Whether and how the label of a heading becomes its short version, in case no `#short-heading` is specified. Used by `utils.display-current-short-heading`, the progressive outlines and the navigation of the themes.
///
///   `none` (the default) turns the behaviour off. `auto` converts the label via `(self: none, lbl) => utils.titlecase(lbl.replace(regex("^[^:]*:"), "").replace("_", " ").replace("-", " "))`, so a heading with the label `section:my-section` becomes `My Section`.
///
/// -> dictionary
#let config-methods(
  // init
  init: _default,
  cover: _default,
  // dynamic control
  uncover: _default,
  only: _default,
  effect: _default,
  alternatives-match: _default,
  alternatives: _default,
  alternatives-fn: _default,
  alternatives-cases: _default,
  item-by-item: _default,
  item-by-item-fn: _default,
  animate: _default,
  animate-hidden: _default,
  animate-removed: _default,
  // alert interface
  alert: _default,
  // show notes
  // convert label to short heading
  convert-label-to-short-heading: _default,
  ..args,
) = {
  assert(args.pos().len() == 0, message: "Unexpected positional arguments.")
  return (
    methods: _get-dict-without-default((
      init: init,
      cover: cover,
      uncover: uncover,
      only: only,
      effect: effect,
      alternatives-match: alternatives-match,
      alternatives: alternatives,
      alternatives-fn: alternatives-fn,
      alternatives-cases: alternatives-cases,
      item-by-item: item-by-item,
      item-by-item-fn: item-by-item-fn,
      animate: animate,
      animate-hidden: animate-hidden,
      animate-removed: animate-removed,
      alert: alert,
      convert-label-to-short-heading: convert-label-to-short-heading,
    ))
      + args.named(),
  )
}


/// The configuration of important information of the presentation.
///
/// Example:
///
/// ```typst
/// config-info(
///   title: "Title",
///   subtitle: "Subtitle",
///   author: "Author",
///   date: datetime.today(),
///   institution: "Institution",
///   contact: "name@mail.com",
/// )
/// ```
///
/// - title (content): The title of the presentation, which will be displayed in the title slide.
/// - short-title (content, auto): The short title of the presentation, which will usually be displayed in the footer of the slides.
///
///   If you set it to `auto`, it will be the same as the title.
///
/// - subtitle (content): The subtitle of the presentation.
///
/// - short-subtitle (content, auto): The short subtitle of the presentation, which will usually be displayed in the footer of the slides.
///
///   If you set it to `auto`, it will be the same as the subtitle.
///
/// - author (content): The author of the presentation.
///
/// - date (datetime, content): The date of the presentation.
///
///   You can use `datetime.today()` to get the current date.
///
/// - institution (content): The institution of the presentation.
///
/// - contact (content): Contact information for the presentation.
///
/// - logo (content): The logo of the institution.
///
/// - extra (dict): A dict of extra information. You may use it like `extra: (key1: value1, key2: value2)` to pass extra information. A theme can then access it as `self.info.extra.key1`, `self.info.extra.key2`.
///
/// -> dictionary
#let config-info(
  title: _default,
  short-title: _default,
  subtitle: _default,
  short-subtitle: _default,
  author: _default,
  date: _default,
  institution: _default,
  contact: _default,
  logo: _default,
  extra: _default,
  ..args,
) = {
  assert(args.pos().len() == 0, message: "Unexpected positional arguments.")
  return (
    info: _get-dict-without-default((
      title: title,
      short-title: short-title,
      subtitle: subtitle,
      short-subtitle: short-subtitle,
      author: author,
      date: date,
      institution: institution,
      contact: contact,
      logo: logo,
      extra: extra,
    ))
      + args.named(),
  )
}


/// The configuration of the colors used in the theme.
///
/// Example:
///
/// ```typst
/// config-colors(
///   primary: rgb("#04364A"),
///   secondary: rgb("#176B87"),
///   tertiary: rgb("#448C95"),
///   neutral: rgb("#303030"),
///   neutral-darkest: rgb("#000000"),
/// )
/// ```
///
/// IMPORTANT: The colors should be defined in the *RGB* format at most cases.
///
/// There are four main color groups: `primary`, `secondary`, `tertiary`, and `neutral`.
/// Each group includes the base color plus variants: `light`, `lighter`, `lightest`, `dark`, `darker`, `darkest`.
/// For example, `primary`, `primary-light`, `primary-lightest`, `neutral-darkest`, etc.
///
/// -> dictionary
#let config-colors(
  neutral: _default,
  neutral-light: _default,
  neutral-lighter: _default,
  neutral-lightest: _default,
  neutral-dark: _default,
  neutral-darker: _default,
  neutral-darkest: _default,
  primary: _default,
  primary-light: _default,
  primary-lighter: _default,
  primary-lightest: _default,
  primary-dark: _default,
  primary-darker: _default,
  primary-darkest: _default,
  secondary: _default,
  secondary-light: _default,
  secondary-lighter: _default,
  secondary-lightest: _default,
  secondary-dark: _default,
  secondary-darker: _default,
  secondary-darkest: _default,
  tertiary: _default,
  tertiary-light: _default,
  tertiary-lighter: _default,
  tertiary-lightest: _default,
  tertiary-dark: _default,
  tertiary-darker: _default,
  tertiary-darkest: _default,
  ..args,
) = {
  assert(args.pos().len() == 0, message: "Unexpected positional arguments.")
  return (
    colors: _get-dict-without-default((
      neutral: neutral,
      neutral-light: neutral-light,
      neutral-lighter: neutral-lighter,
      neutral-lightest: neutral-lightest,
      neutral-dark: neutral-dark,
      neutral-darker: neutral-darker,
      neutral-darkest: neutral-darkest,
      primary: primary,
      primary-light: primary-light,
      primary-lighter: primary-lighter,
      primary-lightest: primary-lightest,
      primary-dark: primary-dark,
      primary-darker: primary-darker,
      primary-darkest: primary-darkest,
      secondary: secondary,
      secondary-light: secondary-light,
      secondary-lighter: secondary-lighter,
      secondary-lightest: secondary-lightest,
      secondary-dark: secondary-dark,
      secondary-darker: secondary-darker,
      secondary-darkest: secondary-darkest,
      tertiary: tertiary,
      tertiary-light: tertiary-light,
      tertiary-lighter: tertiary-lighter,
      tertiary-lightest: tertiary-lightest,
      tertiary-dark: tertiary-dark,
      tertiary-darker: tertiary-darker,
      tertiary-darkest: tertiary-darkest,
    ))
      + args.named(),
  )
}

/// The configuration of the page layout.
///
/// It is equivalent to the `#set page()` rule in Touying.
///
/// Example:
///
/// ```typst
/// config-page(
///   paper: "presentation-16-9",
///   header: none,
///   footer: none,
///   fill: rgb("#ffffff"),
///   margin: (x: 3em, y: 2.8em),
/// )
/// ```
///
/// - paper (str): A standard paper size to set width and height. The default value is `"presentation-16-9"`.
///
///   You can also use `aspect-ratio` to set the aspect ratio of the paper.
///
/// - header (content): The page's header. Fills the top margin of each page.
///
/// - footer (content): The page's footer. Fills the bottom margin of each page.
///
/// - fill (color): The background color of the page. The default value is `rgb("#ffffff")`.
///
/// - margin (length, dictionary): The margin of the page. The default value is `(x: 3em, y: 2.8em)`.
///   - A single length: The same margin on all sides.
///   - A dictionary: With a dictionary, the margins can be set individually. The dictionary can contain the following keys in order of precedence:
///     - top: The top margin.
///     - right: The right margin.
///     - bottom: The bottom margin.
///     - left: The left margin.
///     - inside: The margin at the inner side of the page (where the binding is).
///     - outside: The margin at the outer side of the page (opposite to the binding).
///     - x: The horizontal margins.
///     - y: The vertical margins.
///     - rest: The margins on all sides except those for which the dictionary explicitly sets a size.
///
/// - numbering (str, function): The numbering style of the page. The default value is `"1"`.
///
///   The values for left and right are mutually exclusive with the values for inside and outside.
///
/// -> dictionary
#let config-page(
  paper: _default,
  header: _default,
  footer: _default,
  fill: _default,
  margin: _default,
  numbering: _default,
  ..args,
) = {
  assert(args.pos().len() == 0, message: "Unexpected positional arguments.")
  return (
    page: _get-dict-without-default((
      paper: paper,
      header: header,
      footer: footer,
      fill: fill,
      margin: margin,
      numbering: numbering,
    ))
      + args.named(),
  )
}


/// Article-mode configuration.
///
/// Controls how slide content is rendered when using article mode via the
/// dual theme. These settings are consumed by `render-content-as-article`
/// and `_wrap-section` in core.typ.
///
/// When you pass `auto` to the `title-block-fn` it will show
/// ```typc
/// (..args) => context{
///   let title = document.title
///   let authors = document.author
///   if type(authors) == array {
///     authors = authors.reduce((a, b) => a + " and " + b)
///   }
///   let date = if document.date == auto {datetime.today()} else {document.date}
///   let description = document.description
///   let keywords = document.keywords
///   if type(keywords) == array {
///     keywords = keywords.reduce((a, b) => a + ", " + b)
///   }
///   align(center, block[
///     #std.title(title)
///
///     *#authors*
///
///     #date.display()
///
///     #v(1em)
///
///     #block(width:page.width*0.6, text(style:"italic", description))
///
///     #text(weight:"semibold", style:"italic", tracking:0.5pt, keywords)
///   ])
/// },
/// ```
///
/// - available-fields (dict): The fields from the config to pass to the article-theme. A dict mapping config to the theme fields. E.g. (the-title: "info.title", the-author: "info.author") will pass the config-info fields `title` and `author` in the config to the theme as `the-title` and `the-author`. Default is (:), which passes no fields.
///
/// - title-block-fn (function): A function returning the title block to show at the beginning of the rendered article. If your theme has an automatic function for this you don't need it. And you can always use `#article-only` before the first slide to show your custom title block. Default is `none`.
///
/// - wrap (dictionary, bool): Which elements float to the side of the text (done with `meander`), and how. At the top level, `false` disables wrapping and `true` floats every extractable candidate with the defaults. In a dictionary, every key other than `width`, `align` and `overrides` names an element function, so `image: true` (the default) floats raw images according to the specified width and alignment defaults, `table: (align: left)` floats tables to left instead. Each takes `false` to stay in the flow, `true` for the shared defaults, or a dictionary of overrides. Tables and figures that do not float are centered at the bottom of the section and all other elements are kept inline. `overrides` is an array of dictionaries with a `target` predicate, for cases a name cannot express. \ Example: \ `config-article(wrap: (
///   width: 40%,
///   image: true,
///   table: (align: left, width: 30%),
///   overrides: ((
///     target: el => el.func() == figure and
///       el.body.func() == image,
///     align: left,
///     width: 40%
///   ),)
/// ))`.\ Recalled or Rendered content is never wrapped. A graphic via `touying-reduce/graphic` is by default not wrapped, but touying marks its graphics in article mode with a graphics marker which you can select via: `graphic-marker-of(cetz.canvas)` for an animated cetz canvas. You can also mark your own graphics to allow the predicate to match: `#graphic-marker(cetz.canvas)[#cetz.canvas(..)]`.
///
/// - linearize (auto, bool, dict): Whether a container that arranges content is flattened into the prose. `auto` (the default) linearizes `#columns(..)`, and a `table` or `grid` that declares no header or footer: declaring one is what says its rows and columns carry meaning. `components.cols` and `side-by-side` internally build a grid without a header. `true` or `false` force it for all three. A dict allows you to specify for each, e.g. `(table: false, grid: auto, columns: true)`. A figure's body is never flattened.
///
/// -> dictionary
#let config-article(
  available-fields: _default,
  title-block-fn: _default,
  wrap: _default,
  linearize: _default,
  ..args,
) = {
  assert(args.pos().len() == 0, message: "Unexpected positional arguments.")
  return (
    article: _get-dict-without-default((
      available-fields: available-fields,
      title-block-fn: title-block-fn,
      wrap: wrap,
      linearize: linearize,
    ))
      + args.named(),
  )
}


/// The default configuration values used when no explicit configuration is provided.
#let default-config = utils.merge-dicts(
  config-common(
    breakable: true,
    clip: false,
    // `auto`: detect whenever `breakable` is false, which is the only time a
    // fixed slide height exists to measure against. An explicit `true` is a
    // request that also warns when `breakable` makes it impossible.
    detect-overflow: auto,
    handout: false,
    handout-subslides: none,
    slide-level: 2,
    slide-fn: slide,
    new-section-slide-fn: none,
    new-subsection-slide-fn: none,
    new-subsubsection-slide-fn: none,
    new-subsubsubsection-slide-fn: none,
    receive-body-for-new-section-slide-fn: false,
    receive-body-for-new-subsection-slide-fn: false,
    receive-body-for-new-subsubsection-slide-fn: false,
    receive-body-for-new-subsubsubsection-slide-fn: false,
    show-strong-with-alert: true,
    datetime-format: auto,
    appendix: false,
    freeze-slide-counter: false,
    zero-margin-header: true,
    zero-margin-footer: true,
    auto-offset-for-heading: false,
    enable-pdfpc: true,
    enable-mark-warning: true,
    reset-page-counter-to-slide-counter: true,
    show-only-notes: false,
    notes-fn: touying-notes,
    show-notes-on-second-screen: none,
    horizontal-line-to-pagebreak: true,
    reset-footnote-number-per-slide: true,
    footnote-style: auto,
    // some black magics for better slides writing,
    // maybe will be deprecated in the future
    nontight-list-enum-and-terms: false,
    align-list-marker-with-baseline: false,
    align-enum-marker-with-baseline: false,
    scale-list-items: none,
    show-hide-set-list-marker-none: true,
    show-bibliography-as-footnote: false,
    article-mode: false,
    export-mode: "slides",
    article-theme: auto,
    enable-frozen-states-and-counters: true,
    frozen-states: (),
    default-frozen-states: _default-frozen-states,
    frozen-counters: (),
    default-frozen-counters: _default-frozen-counters,
    label-only-on-last-subslide: (
      figure,
      math.equation,
      heading,
      footnote,
      // What a reducer that is not animated returns.
      (context []).func(),
    ),
    outline-only-on-last-subslide: true,
    preamble: none,
    default-preamble: _default-preamble,
    slide-preamble: none,
    default-slide-preamble: none,
    subslide-preamble: none,
    default-subslide-preamble: none,
    page-preamble: none,
    default-page-preamble: _default-page-preamble,
  ),
  config-methods(
    // init
    init: _default-init,
    cover: _default-cover,
    // dynamic control
    uncover: utils.uncover,
    only: utils.only,
    effect: utils.effect,
    alternatives-match: utils.alternatives-match,
    alternatives: utils.alternatives,
    alternatives-fn: utils.alternatives-fn,
    alternatives-cases: utils.alternatives-cases,
    item-by-item: utils.item-by-item,
    item-by-item-fn: utils.item-by-item-fn,
    animate: utils.animate,
    animate-hidden: utils.animate-hidden,
    animate-removed: utils.animate-removed,
    // alert interface
    alert: _default-alert,
    // show notes
    // convert label to short heading
    convert-label-to-short-heading: none,
  ),
  config-info(
    title: none,
    short-title: auto,
    subtitle: none,
    short-subtitle: auto,
    author: none,
    date: none,
    institution: none,
    contact: none,
    logo: none,
    extra: (:),
  ),
  config-colors(
    neutral: rgb("#303030"),
    neutral-light: rgb("#a0a0a0"),
    neutral-lighter: rgb("#d0d0d0"),
    neutral-lightest: rgb("#ffffff"),
    neutral-dark: rgb("#202020"),
    neutral-darker: rgb("#101010"),
    neutral-darkest: rgb("#000000"),
    primary: rgb("#303030"),
    primary-light: rgb("#a0a0a0"),
    primary-lighter: rgb("#d0d0d0"),
    primary-lightest: rgb("#ffffff"),
    primary-dark: rgb("#202020"),
    primary-darker: rgb("#101010"),
    primary-darkest: rgb("#000000"),
    secondary: rgb("#303030"),
    secondary-light: rgb("#a0a0a0"),
    secondary-lighter: rgb("#d0d0d0"),
    secondary-lightest: rgb("#ffffff"),
    secondary-dark: rgb("#202020"),
    secondary-darker: rgb("#101010"),
    secondary-darkest: rgb("#000000"),
    tertiary: rgb("#303030"),
    tertiary-light: rgb("#a0a0a0"),
    tertiary-lighter: rgb("#d0d0d0"),
    tertiary-lightest: rgb("#ffffff"),
    tertiary-dark: rgb("#202020"),
    tertiary-darker: rgb("#101010"),
    tertiary-darkest: rgb("#000000"),
  ),
  config-page(
    paper: "presentation-16-9",
    header: none,
    footer: none,
    margin: (x: 3em, y: 2.8em),
    numbering: "1",
  ),
  config-article(
    available-fields: (:),
    title-block-fn: none,
    wrap: (
      width: 50%,
      align: right,
      image: true,
    ),
    linearize: auto,
  ),
  config-store(),
)
/// all the real config prefixes: `("methods", "info", "colors", "page", "article", "store")`
#let _prefixes = ("methods", "info", "colors", "page", "article", "store")

/// Inject configuration changes into a block of content. Changes take effect only within `body` or the slide you call it in. Best used as a show rule. Useful for implementing features like `#show: appendix` or changing the cover method on the fly.
///
/// Example: `#let appendix(body) = touying-set-config((appendix: true), defer:true, body)` and you can use `#show: appendix` to set the appendix for the presentation.
///
/// The keyword `defer` is useful for features like `appendix`, which should not take effect until the next slide starts. All following content is also then wrapped into the preamble, e.g. `counter-update`, set or other show rules. Putting content after a deferred config show rule will not render it visibly in the document.
/// You may even use `#show: touying-set-config.with((slide-preamble: fn), defer:true)` to set a preamble function for the next slide or do similar config changes without calling the `slide` function explicitly.
/// Just relying on the deferred config change's ability to capture functions and running them also in the preamble is considered an antipattern. Use the explicit fields on `#slide` instead.
///
/// - config (dictionary): The new configurations for the presentation.
///
/// - defer (bool): Whether to defer applying the config changes until the next slides preamble. Default is false (apply immediately).
///
/// - body (content): The content of the slide.
///
/// -> content
#let touying-set-config(config, defer: false, body) = [#metadata((
  kind: "touying-set-config",
  config: config,
  defer: defer,
  body: body,
))<touying-temporary-mark>]


/// Begin the appendix of the presentation. The *total* slide number
/// (`utils.last-slide-number`) is frozen at the last non-appendix slide, so
/// appendix slides do not inflate the total shown in footers. The slide counter
/// itself keeps advancing, so an appendix footer reads e.g. `5/3`. To stop the
/// counter as well, use `config-common(freeze-slide-counter: true)`.
///
/// Equivalent to `#show: touying-set-config.with((appendix: true), defer: true)`.
///
/// Example: `#show: appendix`
///
/// - body (content): The content of the appendix.
///
/// -> content
#let appendix(body) = touying-set-config(
  (appendix: true),
  body,
  defer: true,
)


/// Gets the current config at the point of the call. Returns a dict with context evaluated values.
/// You cannot compute with the resulting values, only display it because `touying-get-config` uses a context expression internally. If you need to compute with config values use the callback `touying-fn-wrapper-raw` instead and access what you need on `self` directly.
///
/// Usage:
/// ```typc
/// touying-get-config() // returns the whole config dict
/// touying-get-config().common.handout // returns the value of the "handout" config in the "common" category
/// touying-get-config().handout // same as above. common is also registered at the top level.
/// touying-get-config("common.handout") // same as above. You can also query with a key, and you will get the subconfig or value back.
/// ```
///
/// - key (str): The key of the subconfiguration to retrieve. Default `none`, returns the entire config. May also be passed in as a positional argument.
///   Only necessary when you set custom keys into touyings' config. Theme configuration is naturally available as `touying-get-config().store.long-theme-key`
/// - default (any): The default value to return if the key is not found.
/// -> dict
#let touying-get-config(key: none, default: _default, ..args) = {
  assert(
    args.pos().len() <= 1,
    message: "Only one positional argument is allowed.",
  )
  assert(
    args.named().len() == 0,
    message: "Unexpected named arguments: " + args.named().keys().join(", "),
  )
  assert(
    type(key) == str or key == none,
    message: "Key must be a string or none.",
  )
  assert(
    key == none or args.pos().len() == 0,
    message: "A key may be passed either as named or positional argument, not both.",
  )
  let key_ = key
  if args.pos().len() == 1 {
    key_ = args.pos().first()
  }

  let rec-defer-retrieval(config, keychain, default: _default) = {
    if type(config) == dictionary {
      let defered = (:)
      for k in config.keys() {
        defered.insert(k, rec-defer-retrieval(
          config.at(k),
          keychain + (k,),
          default: default,
        ))
      }
      // The flat top-level keys are also reachable under `common`. Mirror the
      // entries just deferred rather than recursing on the same dictionary,
      // which would never terminate. Only the root has a `common`.
      if keychain == () {
        let common = (:)
        for k in config.keys() {
          if k not in _prefixes {
            common.insert(k, defered.at(k))
          }
        }
        defered.insert("common", common)
      }

      return defered
    } else {
      //when we reached a leaf value in the config, we evaluate it at context time via keychain.
      let read-config = (self: none) => {
        let value = self
        for cur in keychain {
          if cur not in value.keys() and default != _default {
            return default
          }
          value = value.at(cur)
        }
        return repr(value)
      }
      return _raw-mark(read-config)
    }
  }

  let rec-defer-retrieval-with-key(
    config,
    keychain,
    key: none,
    default: _default,
  ) = {
    if type(config) == dictionary {
      if key != none {
        let first-dot = key.position(".")
        let this-key = none
        let rest-key = none
        if first-dot == none {
          this-key = key
          rest-key = none
        } else {
          this-key = key.slice(0, first-dot)
          rest-key = key.slice(first-dot + 1)
        }
        // `common` is a virtual category holding the flat top-level keys, so it
        // only exists at the root - `page.common` is an ordinary miss.
        if this-key == "common" and keychain == () {
          if rest-key == none {
            let common = (:)
            for k in config.keys() {
              if k not in _prefixes {
                common.insert(k, rec-defer-retrieval(
                  config.at(k),
                  keychain + (k,),
                  default: default,
                ))
              }
            }
            return common
          }
          // Compare whole segments: `common.storefront` is a plain key lookup,
          // only `common.store` names the category.
          if rest-key.split(".").first() in _prefixes {
            if default != _default {
              return default
            }
            panic(
              "`"
                + rest-key.split(".").first()
                + "` is a config category, not a key under `common`: "
                + key,
            )
          }
          return rec-defer-retrieval-with-key(
            config,
            keychain,
            key: rest-key,
            default: default,
          )
        }

        if this-key in config.keys() {
          return rec-defer-retrieval-with-key(
            config.at(this-key),
            keychain + (this-key,),
            key: rest-key,
            default: default,
          )
        } else {
          // store on keychain anyway, but set config to none,
          // we use the fn-wrapper to try to retrieve the value instead at context time
          // will likely break, but who knows what users do.
          let rest-keychain = if rest-key != none {
            rest-key.split(".")
          } else {
            ()
          }
          return rec-defer-retrieval(
            none,
            keychain + (this-key,) + rest-keychain,
            default: default,
          )
        }
      } else {
        // key == none, got to the end of given key, before found a leaf value. returns the deferred unresolved config
        return rec-defer-retrieval(config, keychain, default: default)
      }
    } else if key == none {
      // found a value and key is also empty, returned deferred result
      return rec-defer-retrieval(none, keychain, default: default)
    } else {
      // got a leaf value, but key is not empty.
      if default != _default {
        return default
      }
      panic(
        "Key not found in config. Resolved correctly: "
          + keychain.join(".")
          + ", but got unresolved part: "
          + key,
      )
    }
  }

  if key_ == none {
    return rec-defer-retrieval(default-config, (), default: default)
  } else {
    return rec-defer-retrieval-with-key(
      default-config,
      (),
      key: key_,
      default: default,
    )
  }
}
