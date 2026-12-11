#import "utils.typ"
#import "configs.typ"
#import "core/article.typ": render-content-as-article
#import "core/slides.typ": split-content-into-slides, touying-slide
#import "core/animation.typ": touying-slide-wrapper
#import "magic.typ"
#import "extern.typ": warning

#import "../themes/article.typ": article-theme as _default-article-theme

/// Internal slide function for article mode.
///
/// In article mode, slides render their content inline (no page breaks).
/// Animations show the final state. Multiple bodies are linearized sequentially.
/// Use a raw slide wrapper to avoid theme stuff.
#let _article-slide(
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: config,
    repeat: repeat,
    setting: setting,
    composer: composer,
    ..bodies,
  )
})

#let _get-available-fields(config, requested_fields) = {
  let _recursive-has(dict, path) = {
    if path == none {
      return true
    }

    let parts = path.split(".")
    if parts.len() == 0 {
      return true
    }

    let key = parts.remove(0)
    if key in dict {
      return _recursive-has(dict.at(key), parts.join("."))
    }
    false
  }

  let _recursive-get(dict, path) = {
    if path == none {
      return dict
    }
    let parts = path.split(".")
    let key = parts.remove(0)
    _recursive-get(dict.at(key), parts.join("."))
  }

  let avail_fields = (:)
  for (k, v) in requested_fields {
    if v.starts-with("common.") {
      v = v.slice(7) // remove "common." prefix
    }
    assert(
      _recursive-has(config, v),
      message: "Requested field \"" + v + "\" not found in config.",
    )
    avail_fields.insert(k, _recursive-get(config, v))
  }

  avail_fields
}

/// Splits the body into slides and lays them out, with the frontend of the
/// config if it applies to the compilation and as pages otherwise.
#let _lay-out-slides(self: none, given: (), body) = {
  let as-pages(self) = {
    show: split-content-into-slides.with(
      self: self,
      is-first-slide: true,
      is-outer-call: true,
    )
    body
  }
  let frontend = self.at("frontend", default: none)
  if frontend == none {
    return as-pages(self)
  }
  assert(
    ("select", "wrap", "emit-page").all(key => key in frontend),
    message: "frontend needs the keys select, wrap and emit-page.",
  )
  context {
    if (frontend.select)() {
      let frontend-config = frontend.at("config", default: (:))
      if type(frontend-config) == function {
        // What the user set, without the defaults, which a frontend can tell from them.
        frontend-config = frontend-config(utils.merge-dicts((:), ..given))
      }
      let frontend-self = utils.merge-dicts(
        self,
        frontend-config,
        (emit-page: frontend.emit-page),
      )
      (frontend.wrap)(self: frontend-self, as-pages(frontend-self))
    } else {
      as-pages(self)
    }
  }
}

/// Touying slides function.
///
/// Example:
///
/// ```typst
/// #show: touying-slides.with(
///   config-page(paper: "presentation-" + aspect-ratio),
///   config-common(
///     slide-fn: slide,
///   ),
///   ..args,
/// )
/// ```
///
/// - args (arguments): The configurations of the slides. For example, you can use `config-page(paper: "presentation-16-9")` to set the aspect ratio of the slides.
///
/// - body (content): The contents of the slides.
///
/// -> content
#let touying-slides(..args, body) = {
  let given = args.pos()
  // get the default config
  let args = (configs.default-config,) + args.pos()
  let self = utils.merge-dicts(..args)

  // get compiler args
  let _export-mode = utils.get-input(key: "export-mode")
  if (_export-mode != none) {
    self.insert("export-mode", _export-mode)
    // Command-line output selection is documented as overriding everything
    // in the source, including the low-level article-mode compatibility flag.
    self.insert("article-mode", _export-mode == "article")
  }

  // resolve export-mode and apply handout flag
  let export-mode = self.at("export-mode", default: "slides")
  assert(
    export-mode in ("presentation", "handout", "slides", "article"),
    message: "export-mode must be \"presentation\", \"handout\", \"slides\", or \"article\"",
  )
  if export-mode == "handout" {
    self.handout = true
  } else if export-mode == "presentation" {
    self.handout = false
  }

  set document(
    ..(
      if type(self.info.title) in (str, content) {
        (title: self.info.title)
      } else {}
    ),
    ..(
      if type(self.info.author) in (str, array) {
        (author: self.info.author)
      } else if (
        type(self.info.author) == content
      ) { (author: utils.markup-text(self.info.author)) } else {}
    ),
    ..(
      if type(self.info.date) in (datetime,) { (date: self.info.date) } else {}
    ),
  )

  // apply article-mode overrides to self before any other processing
  if export-mode == "article" or self.at("article-mode", default: false) {
    //don't set export-mode as a field on self, use article-mode flag instead.
    self = utils.merge-dicts(self, (
      page: utils.merge-dicts(self.at("page", default: (:)), (
        header: none,
        footer: none,
      )),
      slide-fn: _article-slide,
      article-mode: true,
      handout: true,
      reset-page-counter-to-slide-counter: false,
      reset-footnote-number-per-slide: false,
      enable-pdfpc: false,
      freeze-slide-counter: true,
      // Neutralize theme's init (25pt text, heading styles, etc.)
      methods: utils.merge-dicts(self.at("methods", default: (:)), (
        init: (self: none, body) => body,
      )),
    ))
  }

  // warn if both breakable and detect-overflow are set in slides mode
  if (
    not self.at("article-mode", default: false)
      and self.at("detect-overflow", default: auto) == true
      and self.at("breakable", default: true)
  ) {
    warning(
      "`config-common(detect-overflow: true)` cannot take effect while "
        + "`breakable` is true.",
    )
  }

  show: body => {
    if self.at("scale-list-items", default: none) != none {
      magic.scale-list-items(
        scale: self.at("scale-list-items", default: none),
        body,
      )
    } else {
      body
    }
  }

  show: body => {
    if (
      not self.at("article-mode")
        and self.at("nontight-list-enum-and-terms", default: false)
    ) {
      magic.nontight-list-enum-and-terms(body)
    } else {
      body
    }
  }

  show: body => {
    if (
      not self.at("article-mode")
        and self.at("align-enum-marker-with-baseline", default: false)
    ) {
      magic.align-enum-marker-with-baseline(body)
    } else {
      body
    }
  }

  show: body => {
    if (
      not self.at("article-mode")
        and self.at("align-list-marker-with-baseline", default: false)
    ) {
      magic.align-list-marker-with-baseline(body)
    } else {
      body
    }
  }

  show: body => {
    if (
      not self.at("article-mode")
        and self.at("show-hide-set-list-marker-none", default: true)
    ) {
      magic.show-hide-set-list-marker-none(body)
    } else {
      body
    }
  }

  //keep also for doc-mode
  show: body => {
    if self.at("show-bibliography-as-footnote", default: false) {
      magic.bibliography-as-footnote(self: self, body)
    } else {
      body
    }
  }

  // get the init function and show.
  let init = if "init" in self.methods and type(self.methods.init) == function {
    self.methods.init.with(self: self)
  } else {
    body => body
  }
  show: init

  //final show rules either presentation or article mode.
  if self.at("article-mode", default: false) {
    let auto-title-block() = context {
      let title = document.title
      let authors = document.author
      if type(authors) == array {
        authors = authors.reduce((a, b) => a + " and " + b)
      }
      let date = if document.date == auto {
        datetime.today()
      } else {
        document.date
      }
      let description = document.description
      let keywords = document.keywords
      if type(keywords) == array {
        keywords = keywords.reduce((a, b) => a + ", " + b)
      }
      align(center, block[
        #std.title(title)

        *#authors*

        #date.display()

        #v(1em)

        #block(width: page.width * 0.6, text(style: "italic", description))

        #text(weight: "semibold", style: "italic", tracking: 0.5pt, keywords)
      ])
    }

    // show the theme and then render the content into it.
    let doc-theme-fn = self.at("article-theme", default: auto)
    let doc-theme = if doc-theme-fn == auto { _default-article-theme } else {
      doc-theme-fn
    }
    let avail-fields = self.at("article").at("available-fields", default: ())
    let doc-fields = _get-available-fields(self, avail-fields)
    show: doc-theme.with(..doc-fields)

    //show the title block
    let title-block-fn = self.at("article").at("title-block-fn", default: none)
    if title-block-fn == none {
      //do nothing
    } else if title-block-fn == auto {
      auto-title-block()
    } else if type(title-block-fn) == function {
      utils.call-or-display(self, title-block-fn)
    } else {
      panic(
        "title-block-fn must be a function or auto or none. Got: "
          + repr(title-block-fn),
      )
    }

    // The article is rendered by Typst's own HTML export, which a frontend has
    // no part in, so that switching the export mode keeps compiling.
    if self.at("frontend", default: none) != none {
      context if (self.frontend.select)() {
        warning(
          "article mode is rendered by Typst's own HTML export, the export frontend of the config is not used.",
        )
      }
    }

    show: render-content-as-article.with(self: self)

    body
  } else {
    show: _lay-out-slides.with(self: self, given: given)
    body
  }
}
