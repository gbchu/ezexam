#import "tools.typ": _preprocess-content

#let _CHOICE_MIN_GAP = .15in

#let _format-choice(choice, label, indent, body-indent, label-position) = {
  if choice.func() not in (image, table) {
    return par(
      hanging-indent: indent + body-indent + measure(label).width,
      h(indent) + label + h(body-indent, weak: true) + _preprocess-content(choice),
    )
  }

  // 选项为图片、表格的处理
  set grid(inset: (left: indent), align: center)
  if label-position == bottom {
    grid(
      pad(bottom: body-indent, choice),
      label,
    )
  } else {
    grid(
      columns: 2,
      label, pad(left: body-indent, choice),
    )
  }
}

#let _count-columns(container-width, choice-number, max-choice-width, columns) = {
  // 如果未指定列数,则自动排列,默认4列
  if columns == auto {
    columns = 4
    // 排成1行,选项之间的间距
    let choice-gap = container-width / choice-number - max-choice-width
    if choice-gap < _CHOICE_MIN_GAP {
      columns = 2
      // 排成2行,选项之间的间距
      if choice-gap * 2 + max-choice-width < _CHOICE_MIN_GAP { columns = 1 }
    }
  }
  columns
}

#let choices(
  columns: auto,
  c-gap: 0pt,
  r-gap: auto,
  indent: 0pt,
  body-indent: 5pt,
  top: 0pt,
  bottom: 0pt,
  label: "A.",
  label-position: left,
  ..options,
) = {
  let args-named = options.named()
  assert(args-named.len() == 0, message: "ezexam: choices no " + repr(args-named) + " parameters")
  // 使用layout获取当前父元素的宽度
  layout(container => {
    let choices-arr = options.pos()
    let choice-number = choices-arr.len()
    assert(choice-number > 0, message: "ezexam: choices must have at least one option")
    // 拼接选项并添加标签和间距;获取选项中最长的宽度
    let max-width = 0pt
    for i in range(choice-number) {
      choices-arr.at(i) = _format-choice(
        [#choices-arr.at(i)],
        numbering(label, i + 1),
        indent,
        body-indent,
        label-position,
      )

      if columns != auto { continue }
      max-width = calc.max(max-width, measure(choices-arr.at(i)).width)
    }

    v(top)
    grid(
      columns: _count-columns(container.width, choice-number, max-width + c-gap, columns) * (1fr,),
      column-gutter: c-gap,
      row-gutter: if r-gap == auto { par.leading } else { r-gap },
      align: horizon,
      ..choices-arr
    )
    v(bottom)
  })
}

