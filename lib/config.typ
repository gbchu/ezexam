// 页面预设
#let a3 = (paper: "a3", margin: 1in, columns: 2, flipped: true)
#let a3-binding = (..a3, margin: (inside: 1.2in, outside: .8in, y: 1in))

#let a3-3cols = (..a3, columns: 3)
#let a3-3cols-binding = (..a3-binding, columns: 3)

#let a4 = (paper: "a4", margin: 1in, columns: 1, flipped: false)
#let a4-binding = (..a4, margin: (inside: 1.2in, outside: .8in, y: 1in))

#let a4-2cols = (..a4, columns: 2)
#let a4-2cols-binding = (..a4-binding, columns: 2)

#let a4-landscape = (..a4, flipped: true)
#let a4-landscape-binding = (..a4-binding, flipped: true)

#let a4-landscape-2cols = (..a4-landscape, columns: 2)
#let a4-landscape-2cols-binding = (..a4-landscape-binding, columns: 2)

#let a4x3 = (..a4-landscape, height: 630mm, width: 297mm, columns: 3)
#let a4x3-binding = (..a4x3, margin: (inside: 1.2in, outside: .8in, y: 1in))

#let a4x4 = (..a4-landscape, height: 840mm, width: 297mm, columns: 4)
#let a4x4-binding = (..a4x4, margin: (inside: 1.2in, outside: .8in, y: 1in))

#let b5 = (paper: "jis-b5", margin: 1in, columns: 1, flipped: false)
#let b5-binding = (..b5, margin: (inside: 1.2in, outside: .8in, y: 1in))

#let b5-2cols = (..b5, columns: 2)
#let b5-2cols-binding = (..b5-binding, columns: 2)

#let b5-landscape = (..b5, flipped: true)
#let b5-landscape-binding = (..b5-binding, flipped: true)

#let b5-landscape-2cols = (..b5-landscape, columns: 2)
#let b5-landscape-2cols-binding = (..b5-landscape-binding, columns: 2)

// 字体
#let heiti = ("SimHei", "Noto Sans CJK SC")
#let kaiti = ("STKaiti",)
