#import "config.typ": heiti
#import "const.typ": CIRCLE, TEXT
#import "counter.typ": counter-title
#import "state.typ": answer-color-state, answer-state, chapter-pages-state, page-restart-state, real-page-state

// enum 列表的编号方式
#let _enum-numbering(number-style) = (..n) => {
  assert(
    type(number-style) == array and number-style.len() > 0,
    message: "ezexam: enum-numbering must be a non-empty array",
  )
  let nums = n.pos()
  numbering(number-style.at(nums.len() - 1, default: number-style.last()), nums.last())
}

#let _patch-font(font) = text.font.slice(0, -1) + font

#let _fallback(value, default) = if value == auto { default } else { value }

#let _get-margin-x(margin, default-margin: 1in) = {
  let page-margin = _fallback(margin, default-margin)
  if type(page-margin) != dictionary {
    return (l: page-margin, r: page-margin)
  }

  if "right" in page-margin.keys() or "left" in page-margin.keys() {
    return (
      l: page-margin.at("left", default: default-margin),
      r: page-margin.at("right", default: default-margin),
    )
  }

  let m-left = page-margin.at("inside", default: 1.2in)
  let m-right = page-margin.at("outside", default: .8in)
  if (calc.even(real-page-state.get())) {
    (m-left, m-right) = (m-right, m-left)
  }

  (l: m-left, r: m-right)
}

#let _get-margin-y(margin, default-margin: 1in) = {
  let page-margin = _fallback(margin, default-margin)
  if type(page-margin) == dictionary {
    return (
      t: page-margin.at("top", default: default-margin),
      b: page-margin.at("bottom", default: default-margin),
    )
  }
  (t: page-margin, b: page-margin)
}

#let _first-is-enum(body) = body.func() == enum.item
#let _first-is-list(body) = body.func() == list.item
#let _reset-marker() = {
  let current-marker = list.marker
  let marker-type = type(current-marker)
  if marker-type == array { return (current-marker.first(), ..current-marker) }
  if marker-type == function { return items => current-marker(items - 1) }
  current-marker
}

#let _handle-marker(marker, item) = {
  let item-body = item.body
  item-body = if item-body.has("children") { item-body.children } else { (item-body,) }
  (marker, ..item-body).join()
}

// 修复当题目以列表开头且数学公式高度较高时，题号和列表对不齐的问题
#let _handle-list-item(body) = {
  if _first-is-enum(body) {
    return _handle-marker(
      box(numbering(enum.numbering, _fallback(enum.start, 1))) + h(enum.body-indent, weak: true),
      body,
    )
  }
  if _first-is-list(body) {
    return _handle-marker(
      box(list(marker: _reset-marker(), none)),
      body,
    )
  }
  body
}

// 以特殊字符，数学公式开头的行特殊处理
#let _SPECIAL-CHAR-REGEX = regex("[《（【]")
#let _trim-left-space(body) = {
  if body.func() == math.equation {
    assert(not body.block, message: "ezexam: block level formulas are not allowed at the beginning!")
    return h(-.25em) + body
  }
  show _SPECIAL-CHAR-REGEX: it => box(it)
  body
}

#let _is_empty(body) = body in ([ ], parbreak(), [])

#let _preprocess-content(body) = {
  if _is_empty(body) { return body }
  let children = if body.has("children") { body.children } else { (body,) }
  // 去除开头的空行、换行
  if _is_empty(children.first()) { children = children.slice(1) }
  let first-item = children.first()
  children.first() = _trim-left-space(_handle-list-item(first-item))
  // 去除新的段落以数学公式开头时，左侧加间距的问题
  show parbreak: [ \ ]
  // 恢复原来的列表标记，避免题干中出现的列表标记从第2个样式开始
  set list(marker: _reset-marker())
  // 若题干以有序列表开头，则后续编号 +1
  set enum(start: _fallback(enum.start, 1) + 1) if _first-is-enum(first-item)

  children.join()
}

// 生成弥封线
#let _create-seal(
  info: (:),
  line-type: "dashed",
  decoration: none,
  supplement: none,
  rotate-deg: 0deg,
  rotate-origin: center + horizon,
) = rotate(rotate-deg, origin: rotate-origin)[
  #assert(type(info) == dictionary, message: "ezexam: expected dictionary, found " + str(type(info)))
  #set par(spacing: 10pt)
  #set text(font: heiti, 1.0909em)
  #set align(center)
  #set grid(columns: 2, align: horizon, gutter: .5em)
  #if supplement != none { text(tracking: 4.724em, supplement) }
  #grid(
    columns: if info.len() == 0 { 1 } else { info.len() },
    gutter: 1em,
    ..for (key, value) in info {
      (
        grid(
          key,
          value,
        ),
      )
    }
  )

  #if decoration == none {
    line(length: 100%, stroke: (dash: line-type))
    return
  }

  #let value = (
    { CIRCLE }: 4 * (circle(width: 1.25em, stroke: .5pt),),
    { TEXT }: ("弥", "封", "线", none),
  ).at(decoration)

  #let seal-line = (4 * (line(length: 100%, stroke: (dash: line-type)),)).zip(value).flatten().slice(0, -1)

  #grid(
    columns: seal-line.len(),
    align: horizon,
    ..seal-line,
  )
]

// 一种页码格式: "第x页（共xx页）
#let zh-arabic(prefix: none, suffix: none) = (..nums) => {
  let arr = nums.pos()
  [#prefix;第#arr.first()页（共#arr.last()页）#suffix]
}

#let tag(
  body,
  color: fuchsia,
  font: auto,
  weight: 400,
  prefix: "【",
  suffix: "】",
) = context text(
  font: _fallback(font, text.font.slice(0, -1) + heiti),
  weight: weight,
  color,
)[#prefix#body#box(suffix)#h(0.45em, weak: true)]

// 图文混排
#let text-figure(
  figure: none,
  figure-x: 0pt,
  figure-y: 0pt,
  top: 0pt,
  bottom: 0pt,
  gap: 0pt,
  style: "tf",
  text,
) = context {
  assert(style in ("tf", "ft"), message: "ezexam: style expected 'tf', 'ft'")
  let body = (
    text, // [ \ ] 是为了在当前页还有一行时，换页
    [ \ ] + box(place(dx: figure-x, dy: figure-y - par.leading * 2, figure)),
  )

  let columns = (1fr, measure(figure).width)
  let gap = -figure-x + gap
  if style == "ft" {
    body = body.rev()
    columns = columns.rev()
    gap = figure-x + gap
  }

  grid(
    columns: columns,
    inset: (top: top, bottom: bottom),
    gutter: gap,
    ..body,
  )
}

// 指定开始页码
#let page-restart(num: 1) = context {
  assert(type(num) == int and num > 0, message: "ezexam: num expected positive integer")
  pagebreak(weak: true)
  let chapter-index = counter-title.get().first() - 1
  let chapter-final = counter-title.final().first() - 1
  if chapter-index < 0 or chapter-index == chapter-final { return } // 处于目录页或最后一页时，不重新开始页码
  let current = counter(page).get().first() - 1
  let page-restart = page-restart-state.get()
  // 如果重新开始页码，则将之前章节的页码总数更新到当前页码 - 1
  chapter-pages-state.update(pre => {
    for index in range(page-restart, chapter-index + 1) {
      pre.at(index).last() = current
    }
    pre
  })
  page-restart-state.update(chapter-index + 1)
  counter(page).update(num)
}

// 中文着重号
#let _han-zi = regex("\p{Han}")
#let emph-dot(body) = {
  show _han-zi: it => box(it + box(place(dx: -.75em, text("·", 1.5em))))
  body
}

// 波浪线
#let _curve-path = (
  curve.move((0%, 10%)),
  curve.cubic((20%, 0%), (30%, 30%), (50%, 30%), relative: true),
  curve.cubic(auto, (30%, -30%), (50%, -30%), relative: true),
)

#let wave-under(
  body,
  color: black,
  thickness: 0.05em,
  amplitude: 0.3em,
  wave-width: 0.4em,
  offset: 0.2em,
) = context {
  let amplitude = amplitude.to-absolute()
  let wave = tiling(
    size: (wave-width.to-absolute(), amplitude),
    curve(stroke: (thickness.to-absolute()) + color, .._curve-path),
  )
  underline(
    stroke: (thickness: amplitude, paint: wave),
    evade: false,
    offset: offset,
  )[#body]
}

// 带圈数字
#let circ-num(num) = {
  assert(type(num) == int and num >= 0 and num <= 20, message: "ezexam: circled number only support 0 ~ 20")
  (
    "⓪",
    "①",
    "②",
    "③",
    "④",
    "⑤",
    "⑥",
    "⑦",
    "⑧",
    "⑨",
    "⑩",
    "⑪",
    "⑫",
    "⑬",
    "⑭",
    "⑮",
    "⑯",
    "⑰",
    "⑱",
    "⑲",
    "⑳",
  ).at(num)
}

#let eu = $upright(e)$
#let iu = $upright(i)$

// 向量
#let vect(letter) = {
  if [#letter].has("children") { return math.arrow(letter) }
  math.bold(letter)
}

// 作文稿纸
// 把 content 递归展平为逐字原子：(ch, weight, style)，none 表示换行
#let _walk(self, c, weight: 400, style: "normal") = {
  if c.func() == text {
    return c
      .text
      .clusters()
      .map(ch => (
        ch: ch,
        w: c.at("weight", default: weight),
        s: c.at("style", default: style),
      ))
  } else if c.func() == linebreak or c.func() == parbreak {
    return (none,)
  } else if repr(c.func()) == "space" {
    return ()
  } else if c.has("children") {
    return c.children.map(x => self(self, x, weight: weight, style: style)).flatten()
  } else if c.has("body") {
    let w = if c.func() == strong { "bold" } else { weight }
    let s = if c.func() == emph { "italic" } else { style }
    return self(self, c.body, weight: w, style: s)
  } else if c.has("child") {
    return self(self, c.child, weight: weight, style: style)
  }
  assert(false, message: "ezexam: unsupported element in answer: " + repr(c.func()))
}

#let gaozhi(
  cell-width: 7.5mm,
  cell-height: 7.5mm,
  words: 1200,
  cols: auto,
  row-gap: 3.6mm,
  mark-at: 200,
  mark-size: 8pt,
  mark-color: gray,
  mark-width: 5mm,
  stroke: .35pt,
  body,
) = layout(size => {
  assert(
    mark-at == none or type(mark-at) in (int, array),
    message: "ezexam: mark-at must be none, an int, or an array.",
  )

  let cell-width = cell-width.to-absolute()
  let cell-height = cell-height.to-absolute()
  let row-gap = row-gap.to-absolute()
  let n = if cols == auto {
    let avail = size.width.to-absolute() - mark-width.to-absolute()
    assert(
      avail >= cell-width,
      message: "ezexam: insufficient width for a single cell — reduce cell-width or mark-width.",
    )
    calc.floor(avail / cell-width)
  } else { cols }
  let rows = calc.ceil(words / n)
  let cap = n * rows

  let targets = if mark-at == none {
    ()
  } else if type(mark-at) == int {
    assert(
      mark-at > 0 and calc.rem(mark-at, 100) == 0,
      message: "ezexam: mark-at must be a positive multiple of 100.",
    )
    range(mark-at, cap + 1, step: mark-at)
  } else {
    assert(
      mark-at.all(m => type(m) == int and m > 0 and m <= cap and calc.rem(m, 100) == 0),
      message: "ezexam: every mark-at entry must be a positive multiple of 100 within capacity.",
    )
    mark-at
  }

  assert(
    body == none or type(body) == content,
    message: "ezexam: answer must be none or content.",
  )
  let atoms = if body != none and answer-state.get() {
    _walk(_walk, body)
  } else { () }

  let cells = (:)
  let r = 0
  let c = calc.min(4, n - 1) // 第一行是标题，空四格
  for atom in atoms {
    if atom == none or atom.ch == "\n" {
      r += 1
      c = calc.min(2, n - 1)
      continue
    }
    assert(r < rows, message: "ezexam: answer exceeds the grid capacity — increase words.")
    let key = str(2 * r) + "," + str(c)
    let prev = cells.at(key, default: [])
    cells.insert(key, [#prev#align(center + horizon)[#text(
        answer-color-state.get(),
        weight: atom.w,
        style: atom.s,
        atom.ch,
      )]])
    c += 1
    if c >= n {
      c = 0
      r += 1
    }
  }

  for m in targets {
    let key = str(2 * (calc.ceil(m / n) - 1)) + "," + str(n - 1)
    let prev = cells.at(key, default: [])
    cells.insert(key, [#prev#place(bottom + left, dx: cell-width + .25em, text(
        mark-size,
        mark-color,
        [#m],
      ))])
  }

  let gaps = range(rows - 1).map(r => table.cell(y: r * 2 + 1, colspan: n)[])
  let explicit = cells
    .pairs()
    .map(kv => {
      let pos = kv.first().split(",").map(int)
      table.cell(x: pos.at(1), y: pos.at(0), inset: 0pt, kv.last())
    })

  table(
    columns: (cell-width,) * n,
    rows: ((cell-height, row-gap) * (rows - 1)) + (cell-height,),
    stroke: stroke,
    inset: 0pt,
    ..gaps,
    ..explicit,
  )
})
