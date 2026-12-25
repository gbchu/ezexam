# ezexam

![Typst Version](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fgbchu%2Fezexam%2Frefs%2Fheads%2Fmain%2Ftypst.toml&query=%24.package.version&prefix=v&logo=typst&label=package&color=239DAD)
[![Online Documentation](https://img.shields.io/badge/docs-online-007aff)](https://ezexam.pages.dev/)


This template can help Chinese university, primary, middle and high school teachers or students in creating exam or handouts.

## Example
```typst
#import "@preview/ezexam:0.4.0": *
#show: setup.with(
  mode: EXAM,
  paper: a3
)

#title[xx期末考试]

= 选择
#question[
  $(1 + 5"i")"i"$ 的虚部为 #paren[]
  #choices(-1, 0, 1, 6)
]

......

= 填空
#question[
  一个箱子里有 5 个球，分别以 1$~$5 标号，若有放回取三次，记至少取出一次的球的个数 $X$，则 $E(X) =$#fillin[].
]

......

= 解答题
#question(points: 15)[
  设数列 ${a_n}$ 满足 $a_1 = 3"， "a_(n+1) / n = a_n / (n+1) + 1 / (n(n+1))$.
  + 证明：${n a_n}$ 为等差数列；
  + 设 $f(x) = a_1x + a_2x^2 + dots.c + a_m x^m，求 f'(-2)$.
]

......
```

## Changelog

### 0.4.0

#### ⚠️ 破坏性变更
- 最低要求 `Typst 0.15.0`。
- 默认字体调整。
- `choices` 参数 `sapcing` 重命名为 `body-indent`。
- `setup`、`question`、`solution` 参数 `line-height` 重命名为 `line-spacing`，更符合语义。
- `solution-block` 重命名为 `solution-env`。
- 着重号重构为 `emph-dot` 方法（感谢 @arshtyi，[#9](https://github.com/gbchu/ezexam/pull/9)）。
- `question` 方法
  - 参数 `hanging-indent` 被废弃 。
  - 参数 `first-line-indent` 被废弃 。

#### 新增
- `setup`
  - 新增 `font-math` 参数，可单独设置数学字体。
  - 新增 `heading-body-indent` 参数，用于设置标题缩进。
  - 新增 `enum-body-indent` 参数，用于设置有序列表内容缩进。
  - 新增 `list-body-indent` 参数，用于设置无序列表内容缩进。
  - 新增 `outline-chapter-width`、`outline-chapter-weight`、`outline-chapter-color`，可为目录页章节部分添加样式及对齐方式。
  - `paper` 新增预设值：`a3-3cols`、`a3-binding`、`a3-3cols-binding`、`a4-2cols`、`a4-2cols-binding`、`a4-landscape`、`a4-landscape-binding`、`a4-landscape-2cols`、`a4-landscape-2cols-binding`、`a4x3`、`a4x4`、`a4x3-binding`、`a4x4-binding`、`b5`、`b5-binding`、`b5-2cols`、`a4-2cols-binding`、`b5-landscape`、`b5-landscape-binding`、`b5-landscape-2cols`、`b5-landscape-2cols-binding`。
- `question`
  - 新增 `sub-label` 参数，用于设置解答题中子问题的编号方式。
  - 新增 `body-indent` 参数，用于设置题目内容的缩进。
  - 新增 `hang` 参数，用于设置解答题题干的悬挂缩进方式。
- `solution-env` 新增 `paper` 参数，可单独设置解析页面显示方式（如试卷页用 `a3`、解析页用 `a4`）。
- 新增 `set-per-pts` 方法及 `sec-q-cnt`、`per-pts`、`sec-pts`、`tot-pts`、`tot-q-cnt` 常量，用于自动统计小节题量、试卷总题量、小节总分、试卷总分等（感谢 @Naptie，[#8](https://github.com/gbchu/ezexam/pull/8)）。
- `chapter`
  - 新增 `label` 参数，可修改目录页章节编号方式，并修复讲义模式下目录页章节部分缩进不正确的问题（[#10](https://github.com/gbchu/ezexam/issues/10)）。
  - 非 `EXAM` 模式下章节居中显示，不再隐藏；新增 `color`、`size`、`font` 参数。
- 将参考答案加入目录显示。
- 新增 `circ-num` 方法，方便输入带圈数字。
- 新增 `eu`、`iu`，用于输入自然常数和虚数正体；调整平行且相等的形状，符合国内输入样式。
- 新增 `vect` 方法，方便输入向量：单字母加粗，多字母加箭头。
- 新增 `answer-table` 方法，方便解析时按表格展示选择题答案。
- 语文增强
  - 新增 `gaozhi` 方法，方便添加作文格。
  - 新增 `wave-under` 方法，方便添加波浪线。

#### 修复
- 修复 `question` 以列表开头时题号与内容对不齐的问题（[#11](https://github.com/gbchu/ezexam/issues/11)）。
- 修复部分场景下公式中中文字体被自动加粗的问题。
- 修复调节段落行距时，多行选项之间行距不变的问题。
- 修复 `strong` 不生效、`terms` 的 `term` 不加粗的问题。
- 修复 `solution` 以数学公式开头时，左侧与上一段对不齐的问题。
- 修复 `tag` 在 `par-justify` 为 `true` 时对不齐的问题，并优化右间距。
- 修复 `fillin` 左右间距不一致的问题，并调整默认长度。
- 修复 `cover`
  - 页码清零导致目录页未从 1 开始的问题。
  - 试卷开启 `gap-line` 时封面页显示分割线的问题。
- 修复 `draft`
  - 当 `paper` 设置为 `a3` 翻转且分栏的问题。
  - 前置页码递增异常的问题。
- 修复目录页码显示不正确的问题。
- 修复不显示页码时弥封线消失的问题。
- 修复中文的引号使用西文标点的问题 [#12](https://github.com/gbchu/ezexam/issues/12)）。
- 修复 `heading-numbering` 设置为 none 时，报错的问题

#### 变更
- 修改 `setup` 方法的 `par-justify` 和 `gap` 默认值。
- 修改 `question` 方法 `points-prefix`、`label-weight` 默认值。
- 修改 `subject` 方法的 `top`、`bottom` 默认值。

#### 优化
- 优化试卷模式下的多级标题显示，该模式下不显示父标题的编号；在使用多级标题时，通过修改 `heading-numbering` 可以为多级标题设置不同的编号方式，编号规则：编号间按照逗号（,）分隔的字符串

### 0.3.1

#### 新增
- `question` 新增 `show-ref-prefix` 参数，设置引用标签时是否显示前缀。
- `title` 新增 `spacing` 参数，设置标题文字间距。

#### 修复
- 修复题号重置后自动生成的引用标签重复出现的问题（[#7](https://github.com/gbchu/ezexam/issues/7)）。
- 为 `chapter` 重新添加重置题号、小节计数器操作，防止未引入 `title` 方法造成引用标签错误（[#7](https://github.com/gbchu/ezexam/issues/7)）。
- 修复 `question` 值为空时报错信息不正确的问题。
- 修复水印不能调整字体的问题。
- 修复 `subject` 传入数字报错的问题。
- 调整引用标签显示效果，保持与引用显示一致。
- 优化目录显示效果。

#### 变更
- 精简 `solution` 边框参数，合并为 `border-stroke`。
- 废弃 `scoring-box`，与 `score-box` 合并，并为其添加 `show-rater` 参数。

### 0.3.0

#### 新增
- `question` 新增题目引用特性，默认生成 `当前章节-题号` 形式的 label（[#5](https://github.com/gbchu/ezexam/issues/5)）。
  - 新增 `ref-on` 参数，设置是否开启自动生成可引用的 label。
  - 新增 `supplement` 参数，设置引用前缀。
- `setup`
  - 新增 `ref-color`，设置引用颜色。
  - 新增 `list-marker`，设置列表前标记样式。
  - 新增 `list-spacing`，设置列表项间距。
  - 新增 `list-indent`，设置列表项缩进。
  - 新增 `seal-line-scope`，设置弥封线作用域。
- 导出章节、标题、题号计数器。
- 添加对问题题干以行间公式开头时的处理。

#### 修复
- 修复 `EXAM` 下不显示答案时目录页显示弥封线的 bug。
- 修复自 0.2.8 更换字体导致下划线错乱的 bug（[#6](https://github.com/gbchu/ezexam/issues/6)）。
- 修复行间公式上下间距过大的问题（[#6](https://github.com/gbchu/ezexam/issues/6)）。
- 修复 `question` 中手动换行时新行与第一行对不齐的 bug（[#6](https://github.com/gbchu/ezexam/issues/6)）。
- 修复平行线左侧为数字时数字与平行线间无间距的 bug。
- 修复 `pi` 在罗马字体下显示不正确，及其左侧为数字时数字与 `pi` 间有间距的 bug。
- 优化页码实现方法。

### 0.2.9

#### 新增
- 新增 `solution-block` 方法，修改解析模式实现方式。
- 新增 `page-restart` 方法，可设置新章节从指定页码开始。
- `setup`
  - 新增 `seal-line-decoration`，可为弥封线添加额外装饰。
  - 新增 `par-justify`。
  - `page-align` 新增可选值 `odd-r-even-l`。

#### 修复
- 修复 `cover` 手动添加日期时不显示的 bug。
- 修复 `solution` 设置 `inset` 时未设置左右边距导致左右边距失效的 bug。

#### 变更
- 修改 `draft` 参数 `dash` 名为 `line-type`。
- 修改 `fillin` 参数 `len` 默认值为 27.5pt。
- 修改 `title` 参数 `weight` 在 `EXAM` 模式下的默认值为 400。
- 删除 `tag` 的 `x` 参数，并调整其 `prefix` 默认值。
- 优化水印、分割线、弥封线的实现，提高性能。

### 0.2.8

#### 新增
- `question` 新增 `hanging-indent` 参数。
- `tag` 新增 `weight` 和 `x` 参数。
- `setup` 新增 `resume` 参数，可在同一文档中重置题号（[#2](https://github.com/gbchu/ezexam/issues/2)）。
- 添加 `TeX Gyre Termes` 字体。

#### 修复
- 更改 `question` 和 `solution` 核心实现，彻底解决较高公式时题号与题干对不齐的问题。
- 修复以《、【、（ 开头的题目或选项与标签间距离过大的问题。
- 修复 `draft` 未引入 `title` 引起的报错。
- 修复 `fillin` 有时不显示占位符的 bug。
- 修复在线使用 `roman` 时缺少 `Times New Roman` 导致标题西文字体未正确设置的问题。

#### 变更
- 删除 `question` 和 `solution` 的 `padding-top`、`padding-bottom` 参数。
- `question` 的 `body-indent` 修改为 `first-line-indent`。
- 优化 `choice` 方法。
- 优化 `text-figure`，删除 `align` 参数。
- 默认字体修改为 `roman`。
- 修改 `title` 的 `bottom` 和 `subject` 的 `top` 默认值为 0pt。
- 废弃 `answer` 方法和 `multi` 常量。

### 0.2.7

#### 修复
- 修复 `fillin` 指定长度时某些值导致第一行线换行的 bug。
- 修复以数学公式开头的选项与 label 间增加 .25em 间距的问题。

#### 变更
- 优化目录显示效果。
- 优化 `fillin`；`len` 默认值改为 1.5cm。
- 调整黑体字体顺序。

### 0.2.6

- 修复 `fillin` 在页面分栏时不能正确换行的 bug。

### 0.2.5

#### 新增
- 新增 `tag` 方法替代 `color-box`。
- 黑体新增 `Heiti SC`。

#### 修复
- 修复 Mac 用户本地使用时黑体异常的 bug。
- 优化 `paren` 方法。
- 优化 `text-figure`：修复图文在新页最上方且文本较少时图表显示不全的 bug；修复图文位于页尾时较少文本留在当前页、图表也停留当前页并遮挡前面内容的 bug。
- 优化 `fillin`，修复多行线时线之间间隔不等的 bug。

#### 变更
- 废弃 `color-box`。
- 重构 `multi`。
- 将 `ROMAN` 修改为 `roman`。
- 去掉 `noto serif sc`。
- `text-figure` 添加 `align` 参数。
- 废弃 `underdot`，使用新方法实现中文着重号。

### 0.2.4

#### 新增
- `choices` 新增 `label-position` 参数，可在选项为图表时修改标签位置（默认左侧）。

#### 修复
- 优化 `question`，修复题号偏移的 bug。
- 修复修改 `setup` 的 `paper` 参数时只修改部分值报错的 bug。
- 修复 Typst 0.14.0 中数学字体报警告的问题。

#### 变更
- `choices` 的 `body-indent` 改名为 `sapcing`。

### 0.2.3

#### 新增
- 为 `solution` 和 `question` 添加 `line-height` 参数，方便修改内容行间距。

#### 修复
- 修复 `solution` 在 Typst 0.14.0 中题号显示的 bug。
- 优化 `fillin` 方法。
- 优化 `paren`，默认填写英文不再大写。

#### 变更
- 修改 `question` 在 `HANDOUTS` 模式下的题号样式。

### 0.2.2

#### 新增
- 添加常量 `ROMAN`，方便将字体修改为新罗马风格。

#### 修复
- 修复 typst app 中应用模板时字体显示的问题。
- 修复 `choices` 某个选项多行时后续行缩进与第一行不一致的 bug。
- 修复 `subject` 以字符串传入时的 bug。
- 优化题号与题干之间的间距。

#### 变更
- 调整正文默认字体：`Source Han Serif` 改为 `Noto Serif SC`、`Noto Serif CJK SC`；黑体添加 `Noto Sans SC`、`Noto Sans CJK SC`。
- 调整代码逻辑，字体调整时其它所有西文字体统一修改。
- 精简 `setup` 参数，删除 `font-math`，使用 `font` 参数即可完成正文字体和西文字体设置。
- 调整 π 在罗马字体下的显示样式。
- 修改平行符号为倾斜。
- 重写 `fillin`，实现根据长度生成空线并自动换行。

### 0.2.1

#### 新增
- 西文字体新增 Times New Roman 风格；前提是安装 STIX 2 系列字体，未安装则默认使用 New Computer Modern Math。

#### 修复
- 修复试卷模式下生成 PDF 后书签显示题目大标题的问题，确保只显示章节。
- 优化代码。

### 0.2.0

#### 新增
- 添加 `cover` 方法，可生成封面。
- 添加 `underdot` 方法，可在一些场景下为文本添加着重号。

### 0.1.9

#### 新增
- `text-figure` 新增 `figure`、`style`、`gap` 参数。

#### 修复
- 优化 `question`：修复一个文档中多套试卷时报警告的问题。

#### 变更
- `text-figure` 的 `text` 修改为位置参数。
- 优化 `title`、`score-box`、`scoring-box` 方法。
- 优化代码。

### 0.1.8

#### 新增
- 为 `mode` 添加新值 `SOLUTION`，答案解析独立于试题时可用此值快速统一格式。
- `notice` 新增 `indent`、`hanging-indent` 参数。

#### 修复
- 修复 `color-box` 报错的 bug。
- 优化 `secret`、`zh-arabic` 方法。
- 优化 `question` 编号实现方式。

#### 变更
- `choices` 参数 `column` 更名为 `columns`，与官方 `columns` 参数一致。
- 废弃 `inline-square`，推荐使用内置 `table` 方法。
- `setup` 的 `enum-numbering` 默认值改为 `（1.i.a）`。

### 0.1.7

#### 新增
- 为 `title` 新增 `color` 参数。
- `solution` 添加 `padding-top`、`padding-bottom` 参数。

#### 修复
- 修复 `solution` 启用 `title` 时解析内容过多、一页放不下导致标题跑到下一页的 bug。
- 修复 `choices` 调整上下外边距导致选项之间距离跟着影响的 bug。

#### 变更
- 优化代码，确保 `heading-size` 只修改一级标题；并将其更名为 `h1-size`。
- `solution` 参数 `above` 更名为 `top`，`below` 更名为 `bottom`，统一参数名。
- 去除 `question` 的 `line-height` 参数；可用新增的 `padding-top`、`padding-bottom` 代替。

### 0.1.6

#### 新增
- 新增化学方程式单线桥、双线桥支持；新增原子、离子结构示意图支持。使用详情见 [`化学相关`](https://ezexam.pages.dev/reference/chem)。

#### 修复
- 修复有序列表内容带 `box` 时编号与内容对不齐的 bug。

### 0.1.5

- 修复水印被图片遮挡的 bug。

### 0.1.4

#### 新增
- 添加水印功能；`setup` 新增 `watermark`、`watermark-size`、`watermark-color`、`watermark-font`、`watermark-rotate` 参数。

#### 修复
- 修复修改弥封线类型时试卷最后一页没有更改的 bug。

#### 变更
- 将 `LECTURE` 修改为 `HANDOUTS`，更符合语义。
- 将 `explain` 修改为 `solution`，更符合语义。

### 0.1.3

#### 新增
- 增加英文完形填空、7 选 5 题型支持，让 `paren` 和 `fillin` 可使用题号作为占位符（[#1](https://github.com/gbchu/ezexam/issues/1)）；使用详情见 [`paren`](https://ezexam.pages.dev/reference/paren) 和 [`fillin`](https://ezexam.pages.dev/reference/fillin)。
- `setup` 新增 `heading-numbering`、`heading-hanging-indent`、`enum-spacing`、`enum-indent`，提供更多自定义设置。

#### 修复
- 修复 `question` 个数超过 9 个时内容对不齐的问题。

#### 变更
- 优化 `choices` 方法。
- 将 `question` 的 `points-separate-par` 修改为 `points-separate`。

### 0.1.2

#### 新增
- 将 `secret` 修改为方法，可自定义显示内容。
- `explain` 新增 `show-number` 参数。
- `setup` 新增 `enum-numbering` 参数。

#### 修复
- 优化 `choices`：选项过长时从第二行开始缩进；修复选项中既有文字又有图表时标签与内容对不齐的问题。

#### 变更
- 将 `question` 的 `with-heading-label` 默认值修改为 `false`。
- `title` 默认值修改为 `none`，默认不显示。

### 0.1.1

- 修复 `choices` 中选项为图片且宽度为百分比时图片宽度无效的问题。

### 0.1.0

- 初版发布。
