#import "config.typ": a4-2cols, heiti, kaiti
#import "const.typ": EXAM, SOLUTION
#import "state.typ": (
  answer-color-state, answer-state, chapter-pages-state, footer-is-separate-state, mode-state, real-page-state,
  subject-state,
)
#import "counter.typ": counter-chapter, counter-explain, counter-question, counter-title
#import "tools.typ": _auto-fallback, _create-seal, _patch-font, _preprocess-content, page-restart
#import "question.typ": tot-pts

// 封面
#let cover(
  title: "ezexam",
  subtitle: none,
  author: none,
  date: auto,
) = {
  set page(footer: real-page-state.update(0), background: none, columns: 1)
  set align(center + horizon)
  text(25pt, title)

  context {
    if subtitle != none {
      text(font: _patch-font(heiti), 22pt)[\ #subtitle]
    }

    if author != none {
      text(font: _patch-font(kaiti), 15pt)[\ 作者：#author]
    }
  }

  [\ #_auto-fallback(date, datetime.today().display("[year]年[month]月[day]日"))]
  counter(page).update(0)
}

#let chapter(body, label: "1．", color: black, size: 1.4em, font: auto) = context {
  pagebreak(weak: true)
  counter-chapter.step()
  let font = _auto-fallback(font, text.font)
  set heading(
    offset: 0,
    numbering: _ => text(color, size, font: font, numbering(label, ..counter-chapter.get())),
  )
  let body = align(center)[= #text(body, color, size, font: font) <chapter>]
  if mode-state.get() == EXAM { place(hide(body)) } else { body }
  counter(heading).update(0)
  counter-question.update(0)
}

#let title(
  body,
  size: auto,
  weight: auto,
  font: auto,
  color: black,
  position: center,
  spacing: 0em,
  top: 0pt,
  bottom: 0pt,
) = context {
  let is-exam = mode-state.get() == EXAM
  set par(spacing: 1.3em) if is-exam
  v(top)
  align(
    position,
    text(
      tracking: spacing,
      weight: if weight == auto {
        if is-exam { 400 } else { 700 }
      } else { weight },
      font: _auto-fallback(font, text.font),
      if size == auto {
        if is-exam { 1.45em } else { 1.68em }
      } else { size },
      color,
      body,
    ),
  )
  v(bottom)
  counter(heading).update(0)
  counter-question.update(0)
  counter-title.step()

  // 收集章节的第 1 页和 本章节要显示的总页数
  let current-page = counter(page).get()
  let final-page = counter(page).final()
  chapter-pages-state.update(pre => {
    pre.push(current-page + final-page)
    pre
  })
}

#let subject(body, size: 1.95em, spacing: 1em, font: heiti, top: 0pt, bottom: 0pt) = {
  set par(spacing: 1.3em)
  v(top)
  align(center, text(tracking: spacing, font: font, size)[#body])
  v(bottom)
  subject-state.update(body)
}

#let secret(body: "绝密★启用前") = place(top, float: true, clearance: 1.5em, text(font: heiti, .909em, body))

#let exam-type(prefix: "试卷类型：", type) = context place(top + right, text(
  font: _patch-font(heiti),
  prefix + type,
))

#let exam-info(
  info: (时间: "120分钟", 满分: tot-pts),
  columns: auto,
  weight: 500,
  font: auto,
  size: 1em,
  gap: 2em,
  top: 0pt,
  bottom: 0pt,
) = context {
  assert(
    type(info) == dictionary and info.len() > 0,
    message: "ezexam: info expected dictionary, found " + repr(info),
  )

  set text(font: _patch-font(heiti), size, weight: weight)
  set align(center)
  grid(
    columns: _auto-fallback(columns, info.len()),
    gutter: gap,
    inset: (top: top, bottom: bottom),
    ..for (key, value) in info { ([#key：#value],) }
  )
}

#let score-box(x: 0pt, y: 0pt, show-rater: true) = place(dx: x, dy: y, right + top, table(
  columns: 2,
  inset: 8pt,
  [得分],
  ..if show-rater { ([~~~~~~~~~], [阅卷人]) } else { ([~~~~~~~~~#v(10pt)],) },
))

#let notice(label: "1.", indent: 2em, hanging-indent: auto, ..children) = context {
  text(font: heiti)[注意事项：]
  set enum(numbering: label, indent: indent, spacing: 1.3em)
  set par(
    hanging-indent: _auto-fallback(hanging-indent, -indent - enum.body-indent - measure(label).width),
    leading: 1.3em,
  )
  for child in children.pos() [+ #par(child)]
}

#let solution-env(name: "参考答案", paper: (:), body) = context {
  if not answer-state.get() { return }
  assert(type(paper) == dictionary, message: "ezexam: paper expected dictionary")
  set page(..paper) if paper.len() > 0
  let pre-mode = mode-state.get()
  let set-mode(_mode) = mode-state.update(_mode)
  let pre-footer-separate = footer-is-separate-state.get()
  let set-separate(_is-separate) = footer-is-separate-state.update(_is-separate)
  counter-explain.update(0)
  pagebreak(weak: true)
  set-mode(SOLUTION)
  set-separate(paper != a4-2cols) // a4 双列 默认页脚不分开
  place(hide[
    #set heading(offset: 1, numbering: none)
    = #text(weight: 700, answer-color-state.get(), 1.1em)[#name] <chapter>
  ])
  title(name)
  body
  pagebreak(weak: true)
  set-mode(pre-mode)
  set-separate(pre-footer-separate)
}

#let solution(
  body,
  title: none,
  title-size: 1.0909em,
  title-weight: 700,
  title-color: white,
  title-bg-color: maroon,
  title-radius: 5pt,
  title-align: top + center,
  title-x: 0pt,
  title-y: 0pt,
  border-stroke: (thickness: .5pt, paint: maroon, dash: "dashed"),
  color: blue,
  radius: 5pt,
  bg-color: white,
  breakable: true,
  line-spacing: auto,
  top: 0pt,
  bottom: 0pt,
  inset: (:),
  show-number: true,
) = context {
  if not answer-state.get() { return }
  assert(type(inset) == dictionary, message: "ezexam: inset expected dictionary, found " + str(type(inset)))
  let inset = (x: 8pt, top: 20pt, bottom: 20pt) + inset
  v(top)
  block(
    width: 100%,
    breakable: breakable,
    inset: inset,
    radius: radius,
    stroke: border-stroke,
    fill: bg-color,
  )[
    #set par(leading: line-spacing) if line-spacing != auto
    // 标题
    #if title != none {
      let title-box = box(fill: title-bg-color, inset: 5pt, radius: title-radius, text(
        title-size,
        weight: title-weight,
        tracking: 3pt,
        title-color,
        title,
      ))
      place(
        title-align,
        dx: title-x,
        dy: -inset.top - measure(title-box).height / 2,
        title-box,
      )
    }

    // 解析题号的格式化
    #counter-explain.step()
    #list(
      marker: if show-number { context numbering("1.", ..counter-explain.get()) },
      text(color, _preprocess-content(body)),
    )
  ]
  v(bottom)
}

// 解析的分值
#let score(points, color: maroon, score-prefix: h(.2em), score-suffix: "分") = text(color)[#box(width: 1fr, repeat(
    $dot$,
    gap: .15em,
  ))#score-prefix#points#score-suffix]


#let answer-table(rows: 2, cell-x: 1.25em, cell-y: .5em, ..answers) = context {
  let answers = answers.pos()
  let length = answers.len()
  let current-explain-idx = counter-explain.get().first() + 1
  set align(center)
  table(
    rows: rows,
    columns: int((length + 1) * 2 / rows),
    inset: (x: 1.25em, y: cell-y),
    [题号],
    ..range(current-explain-idx, current-explain-idx + length).map(str),
    [答案],
    ..answers
  )
  counter-explain.update(pre => pre + length)
}

// 草稿纸
#let draft(
  name: "草稿纸",
  student-info: (
    姓名: underline[~~~~~~~~~~~~~],
    考生号: underline[~~~~~~~~~~~~~~~~~~~~~~~~~~],
    考场号: underline[~~~~~~~],
    座位号: underline[~~~~~~~],
  ),
  line-type: "solid",
  supplement: none,
) = {
  page-restart()
  set page(margin: .5in, footer: none, background: none, flipped: false, columns: 1)
  title(spacing: 1em, bottom: 0pt, name)
  _create-seal(line-type: line-type, supplement: supplement, info: student-info)
}
