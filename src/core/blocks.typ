#import "../utils.typ"
#import "../extern.typ"
#import "tree.typ"

/// ------------------------------------------------
/// Slide block functions via metadata markers
/// (speaker notes, alerts, animated equations/code/reducers)
/// ------------------------------------------------

/// The mark of `touying-fn-wrapper-raw` without the box around it, for a caller
/// that reads its value and takes no label.
///
/// - fn (function): The function the mark calls.
/// - args (arguments): The arguments for the function.
///
/// -> content
#let _raw-mark(fn, args: arguments()) = [#metadata((
  kind: "touying-fn-wrapper-raw",
  fn: fn,
  args: args,
))<touying-temporary-mark>]

/// A raw version of `touying-fn-wrapper` that does not support `last-subslide` or `repetitions`.
/// It is for wrapping functions that should be affected by the repetition counter surrounding them.
/// e.g. `utils.alert`
///
/// Positional arguments are parsed like ordinary slide content, so `#pause`,
/// `#meanwhile` and touying-fn-wrappers (`#only`, `#uncover`, `#effect`, ..) work
/// inside them, as does nesting another `touying-fn-wrapper-raw`.
///
/// A label after the call goes on what the function returns. A sequence, or a
/// result with a label of its own, gets an invisible marker in front that
/// carries the label, so the layout is unchanged. If a `#pause` or the like is
/// inside the arguments, the label is only on the last subslide, and before it the
/// label is renamed to `<label:touying-subslide-N>` for the subslide N, so that
/// `touying-recall` can ask for a subslide. Otherwise the label is on every
/// subslide unless the result's element function is in
/// `label-only-on-last-subslide`.
///
/// - fn (function): The function that will be called like `(self: none, ..args) => { .. }`.
///
/// - args (content): The arguments to pass to the function. Only content is allowed as positional
///   arguments; anything else must be passed as a named argument.
///
/// -> content
#let touying-fn-wrapper-raw(
  fn,
  ..args,
) = box(_raw-mark(fn, args: args))


/// Speaker notes are a way to add additional information to your slides that is not visible to the audience. This can be useful for providing additional context or reminders to yourself.
///
/// Multiple calls on the same slide are combined (accumulated), so all notes are shown together.
///
/// Example:
///
/// ```typ
/// #speaker-note[This is a speaker note]
/// ```
///
/// - mode (str): The mode of the markup text, either `typ` or `md`. Default is `typ`.
///
/// - setting (function): A function that takes the note as input and returns a processed note.
///
/// - subslide (none, auto, int, array, str): Restricts the note to specific subslides, similar to `only`.
///   - `auto` (default): automatically determined from the current pause position. A note placed after `#pause` will automatically appear only from that subslide onward.
///   - `none`: shown on all subslides regardless of position.
///   - int, array, or string: shown only on the specified subslides.
///
/// - note (content): The content of the speaker note. May contain `#pause` to reveal parts progressively.
///
/// -> content
#let speaker-note(
  mode: "typ",
  setting: it => it,
  subslide: auto,
  note,
) = [#metadata((
  kind: "touying-speaker-note",
  mode: mode,
  setting: setting,
  subslide: subslide,
  note: note,
))<touying-temporary-mark>]


/// Alert is a way to display a message to the audience. It can be used to draw attention to important information or to provide instructions.
///
/// -> content
#let alert(body) = touying-fn-wrapper-raw(utils.alert, body)


/// Gives the heading it is written in a short version. Where a heading is
/// shown with `utils.display-current-heading` and does not fit the width it
/// has there, the short version is shown instead. The long heading stays the
/// one of the slide, the outline and the document.
///
/// Example: `== A very long heading that does not fit #short-heading[Short]`
///
/// - body (content): The short version of the heading.
///
/// -> content
#let short-heading(body) = metadata((
  kind: utils._short-heading-kind,
  body: body,
))


/// Animated math equation. Use `pause` and `meanwhile` inside the equation body to reveal terms step by step.
///
/// Write the equation as a raw block (backtick string) or a plain string. Use `pause` (without backslash or `#`) as a pseudo-command inside the equation to insert a pause marker.
///
/// - block (bool): Whether the equation is a block element. Default is `true`.
///
/// - numbering (none, str): The numbering of the equation. Default is `none`.
///
/// - supplement (auto, str): The supplement of the equation. Default is `auto`.
///
/// - scope (dictionary): Extra bindings passed to `eval()` when the body is a string or raw block.
///
/// - body (str, content, function): The equation content. Accepts a raw block (e.g. `` `f(x) = pause x^2` ``), a plain string, or a callback `self => str`.
///
/// -> content
#let touying-equation(
  block: true,
  numbering: none,
  supplement: auto,
  scope: (:),
  body,
) = [#tree._deprecation-warning(
    "touying-equation",
    "0.9.0",
    extra: " Write the equation directly instead: `$ f(x) = #pause x^2 $`. "
      + "Plain math animates everywhere now, including inside `frac`, `mat`, "
      + "`attach` and the other math elements, which this function never "
      + "supported.",
  )#metadata((
    kind: "touying-equation",
    block: block,
    numbering: numbering,
    supplement: supplement,
    scope: scope,
    body: {
      if type(body) == function {
        body
      } else if type(body) == str {
        body
      } else if type(body) == content and body.has("text") {
        body.text
      } else {
        panic("Unsupported type: " + str(type(body)))
      }
    },
  ))<touying-temporary-mark>]


/// Touying can integrate with `mitex` to display math equations.
/// You can use `#touying-mitex` to display math equations with pause and meanwhile.
///
/// Example:
///
/// ```typst
/// #touying-mitex(mitex, `
///   f(x) &= \pause x^2 + 2x + 1  \\
///       &= \pause (x + 1)^2  \\
/// `)
/// ```
///
/// - mitex (function): The mitex function. You can import it by code like `#import "@preview/mitex:0.2.7": mitex`.
///
/// - block (bool): Whether the equation is a block element. Default is `true`.
///
/// - numbering (auto, none, str, function): The numbering of the equation. Default is `auto`, which leaves it to `set math.equation(numbering: ..)`.
///
/// - supplement (auto, none, content, function): The supplement of the equation. Default is `auto`, which leaves it to `set math.equation(supplement: ..)`.
///
/// - body (string, content, function): The content of the equation. It should be a string, a raw text, or a function that receives `self` as an argument and returns a string.
///
/// -> content
#let touying-mitex(
  block: true,
  numbering: auto,
  supplement: auto,
  mitex,
  body,
) = box([#metadata((
  kind: "touying-mitex",
  block: block,
  numbering: numbering,
  supplement: supplement,
  mitex: mitex,
  body: {
    if type(body) == function {
      body
    } else if type(body) == str {
      body
    } else if type(body) == content and body.has("text") {
      body.text
    } else {
      panic("Unsupported type: " + str(type(body)))
    }
  },
))<touying-temporary-mark>])


/// Animated code block. Use a comment-style `pause` or `meanwhile` on its own line to insert animation markers.
///
/// A line is treated as a `pause` or `meanwhile` marker when its only
/// meaningful characters (letters, digits, CJK) exactly spell "pause" or
/// "meanwhile". For example, `// pause`, `# pause`, and `#pause` are all
/// valid markers, while `pause = 1` or `def pause():` are not.
///
/// - block (bool): Whether the raw block is a block element. Default is `true`.
///
/// - lang (auto, none, str): The language for syntax highlighting. Default is `auto`, which takes the language of the raw block body, or else leaves it to `set raw(lang: ..)`. `none` turns highlighting off.
///
/// - fill-empty-lines (bool): Whether to replace hidden lines with layout preserving space. Default is `true`.
///
/// - simple (bool): When `true`, use `#pause;` and `#meanwhile;` as direct split markers (similar to how `touying-mitex` uses `\pause`). Default is `false`.
///
/// - body (str, content, function): The raw code content. Can be a raw block, a string, or a function receiving `self` as an argument.
///
/// -> content
#let touying-raw(
  block: true,
  lang: auto,
  fill-empty-lines: true,
  simple: false,
  body,
) = box([#metadata((
  kind: "touying-raw",
  block: if type(body) == content and body.has("block") { body.block } else {
    block
  },
  lang: if lang == auto and type(body) == content and body.has("lang") {
    body.lang
  } else {
    lang
  },
  fill-empty-lines: fill-empty-lines,
  simple: simple,
  body: {
    if type(body) == function {
      body
    } else if type(body) == str {
      body
    } else if type(body) == content and body.has("text") {
      body.text
    } else {
      panic("Unsupported type: " + str(type(body)))
    }
  },
))<touying-temporary-mark>])


/// Extend external packages with `pause` and `meanwhile` animation support.
///
/// Wraps an external drawing/diagram function (like `cetz.canvas` or `fletcher.diagram`) so that Touying can intercept `pause`/`meanwhile` markers inside its content array and hide/cover items across subslides.
///
/// Define package-specific wrappers once at the top of your document:
///
/// ```typst
/// // CeTZ
/// #let cetz-canvas = touying-reduce.with(cetz)
///
/// // Fletcher
/// #let fletcher-diagram = touying-reduce.with(fletcher)
/// ```
///
/// - reduce (function): The external drawing function. A body passed as one array is handed back as one array (e.g. `cetz.canvas`); directly passed elements are spread as positional arguments (e.g. `lq.diagram`).
///
/// - cover (function): Called with a drawing command when that command should be hidden on the current subslide. Should produce invisible but space-preserving content (e.g. `cetz.draw.hide.with(bounds: true)` or `fletcher.hide`).
///
/// - label (none, str, label): An optional label to identify the graphic for later recall via `touying-recall`. A string is converted to a label automatically. A label written after the call does the same: `#cetz-canvas(..)<diagram>`. It goes on what the reducer returns, whatever element that is, and on the last subslide only, where the subslides before it get `<diagram:touying-subslide-N>`.
///
/// - args (arguments): The positional and named arguments passed to the `reduce` function.
///
/// -> content
#let touying-reducer(
  reduce: arr => arr.sum(),
  cover: arr => none,
  label: none,
  ..args,
) = {
  // std.label: the `label` parameter shadows Typst's own `label()` constructor.
  //
  // The mark stays a single metadata node, which the parser's dispatch loop
  // recognizes. It rides in a box, so that a label written after the call has an
  // element to sit on: the parser takes the box off and puts that label on what
  // the reducer returns, see `expand-mode-marks`. The label of the breadcrumb for
  // touying-recall is emitted by the parser's own "touying-reducer" dispatch
  // case (src/core/parser.typ), alongside the rendered content.
  let real-label = if type(label) == str { std.label(label) } else { label }
  box([#metadata((
    kind: "touying-reducer",
    reduce: reduce,
    cover: cover,
    kwargs: args.named(),
    args: args.pos(),
    label: real-label,
  ))<touying-temporary-mark>])
}

/// Builds the mark for `touying-reduce` given a function.
///
/// - environment (function): Called with the leading positional arguments, the
///   named arguments and the body of the subslide last.
/// - args (arguments): The leading positional arguments and the body last, and
///   the named arguments.
///
/// -> content
#let _reduce-environment(environment, ..args) = {
  assert(
    args.pos().len() > 0,
    message: "`touying-reduce` with a function needs the body as the last positional argument.",
  )
  let (..leading, body) = args.pos()
  touying-fn-wrapper-raw(
    (self: none, body) => environment(..leading, ..args.named(), body),
    body,
  )
}

/// Automatically reduces the content with the given package via predefined bindings or supplied ones. Only works if the package exposes the bindings, or its name and touying defines the bindings given the name.
///
/// You may also supply a reduce function directly. In that case touying will use its default cover methods. This allows e.g. animated theorion theorems and proofs. The reduce function must receive the body to be reduced as its last positional argument. Its leading positional and its named arguments go to the function, and `bindings` is ignored.
///
/// ```typst
/// #let theorem = touying-reduce.with(theorem)
/// #let proof = touying-reduce.with(proof)
/// #theorem(title: "Euclid")[There are infinitely many primes. #pause Really.]
/// ```
///
/// Usage:
/// ```typst
/// #touying-reduce(cetz, {
///   import cetz.draw: *
///
///   rect((0,0), (5,5))
///   (pause,)
///   rect((0,0), (1,1))
///   rect((1,1), (2,2))
///   rect((2,2), (3,3))
///   (pause,)
///   line((0,0), (2.5, 2.5), name: "line")
/// })
/// ```
///
/// - package (module, function): The external package to integrate with touying (see the param bindings for more details). Or a function whose last positional argument is a body of content.
/// - bindings (dictionary): Optional explicit bindings for the reduce and cover functions. Should be a dictionary with keys `reduce` and `cover`, where each value is a closure taking in the module and returning the function you need: e.g. `mod=>mod.hide`. If any fields are `none`, it uses the package's own `touying-reducer-bindings` when they are usable (a dictionary whose `reduce` and `cover` are functions), and otherwise the predefined bindings in `extern.auto-reducer-bindings` given the package's name if the package exposes that.
/// - args (arguments): The positional and named arguments passed to the reduce function.
/// -> content
#let touying-reduce(package, bindings: (reduce: none, cover: none), ..args) = {
  if type(package) == function {
    return _reduce-environment(package, ..args)
  }
  assert(
    type(package) == module,
    message: "Package for reduce() must be a module or a function. Got: "
      + repr(package),
  )
  let pckg = dictionary(package)

  let parse-binding(package, binding) = {
    if type(binding) != function {
      panic(
        "Invalid binding for reduce(): expected a function taking the package module, e.g. `module => module.canvas`, got "
          + repr(binding),
      )
    }
    binding(package)
  }
  assert(
    type(bindings) == dictionary
      and "reduce" in bindings.keys()
      and "cover" in bindings.keys(),
    message: "Invalid `bindings` passed to `touying-reduce()`: expected a dictionary with keys 'reduce' and 'cover', got "
      + repr(bindings),
  )
  if bindings.reduce == none or bindings.cover == none {
    // Where to look the bindings up, in this order:
    // 1. in the package itself, if they are usable (both of them functions)
    // 2. in the auto-reducer-bindings based on the package name
    // 3. fletcher does not expose its name: test its repr, not necessarily
    //    stable, but hey, works
    let check-external-bindings(module, candidate) = (
      type(candidate) == dictionary
        and type(candidate.at("reduce", default: none)) == function
        and type(candidate.at("cover", default: none)) == function
    )
    let own = pckg.at("touying-reducer-bindings", default: none)
    let name = pckg.at("name", default: none)
    bindings = if check-external-bindings(pckg, own) {
      own
    } else if type(name) == str and name in extern.auto-reducer-bindings {
      extern.auto-reducer-bindings.at(name)
    } else if repr(package) == "<module fletcher>" {
      extern.auto-reducer-bindings.at("fletcher")
    } else {
      // Unusable bindings are kept, so that the error below names them.
      own
    }

    assert(
      bindings != none,
      message: "Package "
        + repr(package)
        + " is not supported by `touying-reduce()`. Make sure it either exposes `touying-reducer-bindings` or that touying supports the package and it exposes its name. Natively supported packages are: "
        + repr(extern.auto-reducer-bindings.keys()),
    )
  }

  touying-reducer(
    reduce: parse-binding(
      package,
      bindings.at("reduce"),
    ),
    cover: parse-binding(
      package,
      bindings.at("cover"),
    ),
    ..args,
  )
}

/// A synonym of `touying-reduce` bc often diagrams are the things integrated via `touying-reducer`. For details see `touying-reduce` instead.
#let touying-diagram(
  package,
  bindings: (reduce: none, cover: none),
  ..args,
) = touying-reduce(package, bindings: bindings, ..args)

/// Create a navigation element with links to previous/next subslide/slide and a center icon. Note that physical pages are considered subslides, thus your content breaking the slide into multiple pages will be considered as 'multiple' subslides.
///
/// Usage:
/// ```typst
/// #lr-navigation(
///   icon: sym.rect.stroked.h,
///   nav: sym.triangle,
///   mode: "both",
///   show-useless: false,
/// )
/// ```
///
/// - self: The slide self. If not provided a `touying-fn-wrapper-raw` is used to retrieve it instead. This means this component does not escape the animation structure like `only`, but behaves like `alert` instead.
/// - icon (symbol, content): The icon to display for the navigation.
/// - nav (symbol, dictionary, content): The navigation symbols. By default we use filled symbols as the links to the subslides and stroked symbols as the links to the slides. You can also pass a dictionary with the structure `(filled:(left:any, right:any), stroked:(left:any, right:any))` and you may omit arbitrary fields. We try the best we can to fill the missing fields based on the values and symbols provided. \ For convenvience we allow 'subslide' as a synonym for 'filled' and 'page' and 'slide' as synonyms for 'stroked', so you can also use `(subslide:(left:any, right:any), page:(left:any, right:any))` instead of the above structure.
/// - mode (str): The mode of the navigation item. Can be "both", "subslide" or "page".
/// - show-useless (bool): Whether to show the navigation links when they are useless (e.g. on the first page, the "previous page" link is useless). Default is `true`.
/// -> content
#let lr-navigation(
  self: none,
  icon: sym.rect.stroked.h,
  nav: sym.triangle,
  mode: "both",
  show-useless: true,
) = {
  let inner(self) = {
    let nav-symbols = utils.create-nav-symbols(nav)

    // The pages are those of the document, or the units of a frontend that has none, whose `page-link`
    // says where a link to one of them goes.
    let page-of = utils.get-page-resolver()
    let current-page = page-of(here())
    let last-marks = query(<touying-last-page>)
    let last-physical-page = if last-marks.len() > 0 { page-of(last-marks.last().location()) } else { 1000000 }

    let page-link = self.at("page-link", default: none)
    // A link past the last page is dropped by Typst in a PDF, which has to stay as it was; a frontend's
    // anchors do not exist beyond the last page, so there it goes to the last.
    let clamp(number) = if page-link == none { number } else { calc.min(number, last-physical-page) }
    let prev-page = calc.max(1, current-page - self.subslide - 1)
    let next-page = clamp(current-page - self.subslide + self.repeat + 1)
    let prev-subslide = calc.max(1, current-page - 1)
    let next-subslide = clamp(current-page + 1)

    let x = page.width / 2
    let y = page.height / 2
    let destination(number) = if page-link == none { (page: number, x: x, y: y) } else { page-link(number) }

    let lom = link(destination(prev-page), text(
      top-edge: "bounds",
      bottom-edge: "bounds",
      nav-symbols.stroked.left,
    ))
    let lim = link(destination(prev-subslide), text(
      top-edge: "bounds",
      bottom-edge: "bounds",
      nav-symbols.filled.left,
    ))
    let rim = link(destination(next-subslide), text(
      top-edge: "bounds",
      bottom-edge: "bounds",
      nav-symbols.filled.right,
    ))
    let rom = link(destination(next-page), text(
      top-edge: "bounds",
      bottom-edge: "bounds",
      nav-symbols.stroked.right,
    ))
    let icon = text(top-edge: "bounds", bottom-edge: "bounds", icon)

    if not show-useless {
      if current-page <= 1 {
        lom = hide(lom)
      }
      if current-page - self.subslide < 1 {
        lim = hide(lim)
      }
      if current-page >= last-physical-page {
        rim = hide(rim)
      }
      if current-page - self.subslide + self.repeat >= last-physical-page {
        rom = hide(rom)
      }
    }

    if mode == "both" {
      box(stack(
        dir: ltr,
        spacing: 0.05em,
        ..(lom, lim, icon, rim, rom).map(el => align(horizon, el)),
      ))
    } else if mode == "subslide" {
      box(stack(
        dir: ltr,
        spacing: 0.05em,
        ..(lim, icon, rim).map(el => align(horizon, el)),
      ))
    } else if mode == "page" {
      box(stack(
        dir: ltr,
        spacing: 0.05em,
        ..(lom, icon, rom).map(el => align(horizon, el)),
      ))
    } else {
      panic(
        "Invalid mode for lr-navigation: "
          + repr(mode)
          + ". Expected 'both', 'subslide', or 'page'.",
      )
    }
  }

  if self == none {
    touying-fn-wrapper-raw((self: none) => context inner(self))
  } else {
    context inner(self)
  }
}
