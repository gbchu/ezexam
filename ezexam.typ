#import "lib/const.typ": *
#import "lib/config.typ": *
#import "lib/counter.typ": counter-chapter, counter-question, counter-title
#import "lib/tools.typ": circ-num, emph-dot, eu, gaozhi, iu, page-restart, tag, text-figure, vect, wave-under, zh-arabic
#import "lib/choice.typ": choices
#import "lib/question.typ": per-pts, question, sec-pts, sec-q-cnt, set-per-pts, tot-pts, tot-q-cnt
#import "lib/paren-fillin.typ": fillin, fillinn, paren, parenn
#import "lib/outline.typ": (
  answer-table, chapter, cover, draft, exam-info, exam-type, notice, score, score-box, secret, solution, solution-env,
  subject, title,
)

#let setup(
  mode: HANDOUTS,
  paper: a4,
  page-numbering: auto,
  page-align: center,
  gap: 2cm,
  show-gap-line: false,
  footer-is-separate: true,
  outline-page-numbering: "I",
  outline-chapter-width: auto,
  outline-chapter-weight: 700,
  outline-chapter-color: purple,
  font: (
    (name: "Times New Roman", covers: "latin-in-cjk"),
    (name: "TeX Gyre Termes", covers: "latin-in-cjk"), //（无 Times New Roman 时的 fallback）
    "Noto Serif CJK SC", // 中文字体
  ),
  font-math: (
    "TeX Gyre Termes Math",
    "Noto Serif CJK SC",
  ),
  font-size: 11pt,
  line-spacing: 2em,
  par-spacing: 2em,
  par-justify: true,
  first-line-indent: 0em,
  heading-numbering: auto,
  heading-body-indent: auto,
  heading-hanging-indent: auto,
  h1-size: auto,
  heading-font: heiti,
  heading-color: black,
  heading-top: 20pt,
  heading-bottom: 20pt,
  enum-numbering: "（1.i.a）",
  enum-spacing: 2em,
  enum-indent: 0pt,
  enum-body-indent: 0.5em,
  list-marker: ([•], [‣], [–]),
  list-spacing: auto,
  list-indent: 0pt,
  list-body-indent: 0.5em,
  ref-color: rgb("#0a6e96"),
  resume: true,
  watermark: none,
  watermark-color: rgb("#f666"),
  watermark-font: auto,
  watermark-size: 88pt,
  watermark-rotate: -45deg,
  show-answer: false,
  answer-color: blue,
  show-seal-line: true,
  seal-line-student-info: (
    姓名: underline[~~~~~~~~~~~~~],
    考生号: table(
      columns: 14,
      inset: .8em,
      [],
    ),
    考场号: table(
      columns: 2,
      inset: .8em,
      [],
    ),
    座位号: table(
      columns: 2,
      inset: .8em,
      [],
    ),
  ),
  seal-line-type: "dashed",
  seal-line-decoration: none,
  seal-line-supplement: "弥封线内不得答题",
  seal-line-scope: EVERY_PAGE,
  doc,
) = {
  assert(mode in (HANDOUTS, EXAM), message: "ezexam: mode expected " + HANDOUTS + ", " + EXAM)
  assert(
    type(font) == array and type(heading-font) == array,
    message: "ezexam: font must be an array, e.g., ('Times New Roman','SimHei', ...)",
  )
  import "lib/state.typ": *
  mode-state.update(mode)
  let mode-config = (
    { EXAM }: (
      page-numbering: zh-arabic(prefix: context {
        [#subject-state.get()]
        if (mode-state.get() == SOLUTION) [参考答案] else [试题]
      }),
      outline-target: <chapter>,
      heading-numbering: "一、",
      heading-body-indent: -.3em,
      heading-hanging-indent: 2em,
      heading-offset: 0,
      h1-size: font-size,
    ),
    { HANDOUTS }: (
      page-numbering: "1 / 1",
      outline-target: heading,
      heading-numbering: "1.",
      heading-body-indent: 0em,
      heading-hanging-indent: auto,
      heading-offset: 1,
      h1-size: 1.2em,
    ),
  ).at(mode)

  import "lib/tools.typ": _fallback, _get-margin-x, _get-margin-y, _patch-font
  page-numbering = _fallback(page-numbering, mode-config.page-numbering)
  // 除目录页的页码检测：包含两个1,两个1中间不能是连续空格、包含数字
  let is-match = (
    [#page-numbering].func() == [#zh-arabic].func()
      or (
        type(page-numbering) == str and regex("(?i)^\D*[1i]\D*[^\d\s]\D*[1i]\D*$") in page-numbering
      )
  )

  let seal-line = if mode == EXAM and show-seal-line {
    assert(
      seal-line-scope in (EVERY_PAGE, FIRST_PAGE, ODD_PAGE),
      message: "ezexam: seal-line-scope expected " + EVERY_PAGE + ", " + FIRST_PAGE + ", " + ODD_PAGE,
    )
    assert(
      seal-line-decoration in (TEXT, CIRCLE, none),
      message: "ezexam: seal-line-decoration expected" + TEXT + ", " + CIRCLE + ", " + none,
    )
    import "lib/tools.typ": _create-seal
    _create-seal = _create-seal.with(
      line-type: seal-line-type,
      decoration: seal-line-decoration,
      supplement: seal-line-supplement,
      rotate-deg: -90deg,
      rotate-origin: left + bottom,
    )

    let seal = ({ FIRST_PAGE }: _create-seal(info: seal-line-student-info))
    if seal-line-scope != FIRST_PAGE {
      seal.insert({ ODD_PAGE }, _create-seal())
      if seal-line-scope == EVERY_PAGE {
        seal.insert({ EVERY_PAGE }, _create-seal(rotate-deg: 90deg, rotate-origin: right + bottom))
      }
    }
    seal
  }

  let is-odd-r-even-l = page-align == ODD_R_EVEN_L
  footer-is-separate-state.update(footer-is-separate)
  let _footer(page-numbering, page-is-match: false) = context {
    let counter-page = counter(page)
    let (current-chapter-start-page, total-page) = chapter-pages-state
      .final()
      .at(counter-title.get().first() - 1, default: (1, ..counter-page.final()))
    let current = counter-page.get()
    // 处于分栏下且左右页脚分离
    let page-columns = page.columns
    let footer-is-separate = page-columns > 1 and footer-is-separate-state.get() and not is-odd-r-even-l
    if page-numbering != none {
      if page-is-match { current.push(total-page) }
      if footer-is-separate {
        grid(
          align: center,
          columns: (1fr,) * page-columns,
          ..for _ in range(page-columns) {
            (numbering(page-numbering, ..current),)
            current.first() += 1
          }
        )
        counter(page).update(pre => pre + page-columns - 1)
      } else {
        // 页面的页脚是未分离, 则让奇数页在右侧，偶数页在左侧
        align(
          if is-odd-r-even-l {
            if calc.odd(current.first()) { right } else { left }
          } else { page-align },
          numbering(page-numbering, ..current),
        )
      }
    }

    // 弥封线
    if mode-state.get() != EXAM or seal-line == none { return }
    // 在组多套试卷时，重新把页码按照1，2，3，4... 重新计算
    let current-page = current.first() - current-chapter-start-page + 1
    // 分页时，一页纸页码增加 page-columns - 1
    let page-flipped = page.flipped
    if page-flipped and footer-is-separate and page-numbering != none {
      current-page = calc.ceil(current-page / page-columns - 1)
    }

    let dx = .5cm
    let position = right
    let is-odd = calc.odd(current-page)
    let key = EVERY_PAGE // 默认偶数页
    if is-odd {
      dx = -dx
      position = left
      key = if current-page == 1 { FIRST_PAGE } else { ODD_PAGE }
    }

    let (t, b) = _get-margin-y(page.margin)

    place(
      dx: dx,
      dy: -b,
      position + bottom,
      block(
        width: if page-flipped { page.width } else { page.height } - b - t,
        seal-line.at(key, default: none),
      ),
    )
  }

  let gap-line = context if show-gap-line {
    real-page-state.update(pre => pre + 1)
    let page-columns = page.columns
    if page-columns == 1 { return }
    let page-margin = page.margin
    let (l, r) = _get-margin-x(page-margin)
    let (t, b) = _get-margin-y(page-margin)
    set line(angle: 90deg, stroke: .5pt, length: 100% - t - b)
    set place(left + horizon)
    layout(size => {
      let usable-width = size.width - l - r
      for col in range(1, page-columns) {
        place(
          dx: l + (usable-width / page-columns) * col,
          line(),
        )
      }
    })
  }

  watermark = context if watermark != none {
    let page-columns = page.columns
    place(horizon)[
      #set par(leading: .5em)
      #set text(watermark-size, watermark-color, font: _fallback(watermark-font, text.font))
      #grid(
        columns: page-columns * (1fr,),
        ..page-columns * (rotate(watermark-rotate, watermark),),
      )
    ]
  }

  set page(
    ..a4 + paper,
    background: gap-line,
    foreground: watermark,
    footer: _footer(page-numbering, page-is-match: is-match),
  )
  set columns(gutter: gap)

  set outline(
    target: mode-config.outline-target,
    title: text(1.5em)[#h(1fr)目#h(1em)录#h(1fr)],
  )

  // 讲义模式下小节调用统计分数，题量等，目录的分数题量在目录页正确显示的设置
  show outline.entry: it => {
    let ele = it.element
    if ele.depth != 1 { return it }
    let offset = ele.offset
    if offset == 0 {
      link(
        it.element.location(),
        it.indented(
          box(
            align(text(it.prefix().child, white, weight: outline-chapter-weight, 1.1em), right),
            width: outline-chapter-width,
            fill: outline-chapter-color,
            radius: (left: 5pt),
            inset: 4pt,
          ),
          [#box(
              text(it.body().child, weight: outline-chapter-weight, outline-chapter-color, 1.1em),
              fill: outline-chapter-color.opacify(-92%),
              inset: (x: 2pt, y: 4pt),
            ) #box(width: 1fr, repeat(".", gap: .15em)) #it.page()],
        ),
      )
      // 新的章节则将 heading counter 更新为 0，chapter counter 加 1
      counter-chapter.step()
      counter(heading).update(0)
    } else {
      it
    }

    // 除了章节外的一级标题更新 heading counter
    if offset == 1 {
      counter(heading).step()
    }
  }

  show outline: it => {
    set page(footer: _footer(outline-page-numbering))
    set par(justify: true)
    set heading(offset: 0)
    mode-state.update(OUTLINE)
    it
    pagebreak(weak: true)
    mode-state.update(mode)
    counter(page).update(1)
    // 讲义模式下，目录更新完毕后，heading,chapter counter 重置为 0
    counter(heading).update(0)
    counter-chapter.update(0)
  }

  set par(
    leading: line-spacing,
    spacing: par-spacing,
    first-line-indent: (amount: first-line-indent, all: true),
    justify: par-justify,
  )
  set text(font: font, font-size, lang: "zh")

  set heading(
    numbering: if heading-numbering != none {
      (..item) => {
        let is-exam = mode-state.get() == EXAM
        let heading-numbering = _fallback(heading-numbering, mode-config.heading-numbering)
        let items = item.pos()
        // 试卷模式下，若heading 是字符串且按照逗号(,)分隔
        if is-exam and type(heading-numbering) == str {
          heading-numbering = heading-numbering
            .split(",")
            .filter(v => v.trim() != "")
            .at(item.len() - 1, default: heading-numbering)
        }
        numbering(
          heading-numbering,
          ..if is-exam { (items.last(),) } else { items.filter(v => v > 0) },
        )
        h(_fallback(heading-body-indent, mode-config.heading-body-indent))
      }
    },
    hanging-indent: _fallback(heading-hanging-indent, mode-config.heading-hanging-indent),
    offset: mode-config.heading-offset,
  )
  show heading: it => {
    set par(leading: 1.3em)
    let _mode = mode-state.get()
    let level = it.level
    let size = if (
      (_mode == EXAM and level == 1) or (_mode == HANDOUTS and level == 2) or (_mode == SOLUTION and level <= 2)
    ) { _fallback(h1-size, mode-config.h1-size) } else if (
      // 讲义模式下，由于设置了 offset = 1 导致1级变2，2变3，字体会降一级，这里设置回默认值
      _mode == HANDOUTS and it.depth == 2
    ) { 1.2em } else { 1em }
    set block(above: heading-top, below: heading-bottom)
    text(heading-color, font: _patch-font(heading-font), it, size)
    if not resume { counter-question.update(0) }
  }

  set enum(numbering: enum-numbering, spacing: enum-spacing, indent: enum-indent, body-indent: enum-body-indent)
  set list(marker: list-marker, spacing: list-spacing, indent: list-indent, body-indent: list-body-indent)
  set table.cell(align: horizon + center, stroke: .5pt)
  set underline(offset: .25em)
  show ref: set text(ref-color)

  set math.cases(gap: .75em)
  set math.equation(numbering: "（1）", supplement: [EQ -]) if mode == HANDOUTS
  let space = h(.25em, weak: true)
  show math.equation: it => {
    set text(font: font-math, weight: 400)
    if it.block { it } else { space + math.display(it) + space }
  }

  show math.pi: it => math.upright(it)
  show math.parallel: math.class("relation", [/#h(-.25em)/])
  show math.parallel.eq: math.class("relation", box(
    width: .9em,
    height: 1em,
    baseline: horizon,
    [
      #set line(stroke: (thickness: .04em, cap: "round"))
      // 1. 倾斜平行线
      #place(top + left, dx: .34em, dy: -.1em, line(
        start: (0em, .6em),
        end: (.2em, 0em),
      ))
      #place(top + left, dx: .34em, dy: -.1em, line(
        start: (.16em, .6em),
        end: (.36em, 0em),
      ))

      // 2. 等号
      #place(top + left, dx: .1em, dy: .5em, box(
        width: .7em,
        height: .14em,
        stroke: (y: .04em),
      ))
    ],
  ))

  if show-answer {
    answer-state.update(true)
    answer-color-state.update(answer-color)
  }

  doc
}

