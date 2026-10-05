// boxes.typ — 教科書向けの教育ボックス・章末セクション・部扉
//
// 「仕組み」と「意味づけ」の2層で提供する。
//   仕組み層: callout（見出し付き色ボックス）／ ruled-section（罫線＋ゴシック見出しの
//             章末セクション）／ part（部扉ページ）
//   プリセット層: goal / definition / keypoint / pitfall / example / summary /
//                 exercises / ex-group
// タイトル文言・配色はすべて既定値で、引数で差し替えられる（他言語・他書対応）。
// タイトルのフォントは既定（auto）で apply-yamabook のフォント設定（共有 state）に
// 追随し、見出しと同じ和欧混植（欧文＝sansfont・和文＝sansfont-cjk）で組まれる。
//
// 使い方:
//   #import "@local/yamabook:0.2.0": *
//   #goal[この章では …]
//   #pitfall[「電子が波になる」のではない。…]
//   #callout("発展", fill: …, stroke: …, accent: …)[…]   // 独自ボックスの自作

#import "yamabook.typ": _standalone-page, _yamabook-fonts, _resolve-sans, _part-supplement, _yamabook-theme

// ──────────────────────────────────────────────────────────────
// 仕組み層
// ──────────────────────────────────────────────────────────────

// 見出し付きの色付きボックス。
// タイトル行（sticky）と本文の2ブロック構成にして、ページ境界でタイトルだけが
// 前ページ末に孤立するのを防ぐ。radius 0pt（既定）では継ぎ目は見えない。
// radius を与えた場合はタイトル側に上の角、本文側に下の角を割り当てる。
#let callout(
  title, body,
  fill: luma(245), stroke: luma(180), accent: luma(120),
  radius: 0pt,
  title-font: auto,
) = {
  block(
    width: 100%,
    fill: fill,
    stroke: (left: 3pt + accent, top: 0.5pt + stroke, right: 0.5pt + stroke),
    radius: (top: radius),
    inset: (x: 0.9em, top: 0.7em, bottom: 0.35em),
    above: 1.4em,
    below: 0pt,
    breakable: false,
    sticky: true,
  )[
    #set par(first-line-indent: 0em)
    #context text(font: _resolve-sans(title-font), weight: 700, size: 0.95em, fill: accent)[#title]
  ]
  block(
    width: 100%,
    fill: fill,
    stroke: (left: 3pt + accent, bottom: 0.5pt + stroke, right: 0.5pt + stroke),
    radius: (bottom: radius),
    // タイトル→本文のアキ＝タイトル側 bottom 0.35em ＋ここの top 0.85em。
    // 旧実装（v(0.35em) に段落間スペースが加算され実測 約1.2em）の見た目に合わせる
    inset: (x: 0.9em, top: 0.85em, bottom: 0.7em),
    above: 0pt,
    below: 1.4em,
    breakable: true,
  )[
    #set par(first-line-indent: 0em)
    #body
  ]
}

// 罫線＋ゴシック見出しの章末セクション（まとめ・章末問題など）。
// 見出しは sticky で、直後の本文と切り離されない。
#let ruled-section(title, body, title-font: auto) = {
  block(above: 2em, below: 0.4em, breakable: false, sticky: true)[
    #set par(first-line-indent: 0em)
    #line(length: 100%, stroke: 0.8pt + luma(80))
    #v(0.2em)
    #context text(font: _resolve-sans(title-font), weight: 700, size: 1.1em)[#title]
  ]
  block(above: 0.9em, below: 1.2em)[
    #set par(first-line-indent: 0em)
    #body
  ]
}

// 部扉（中扉）。name 例: "第 I 部"、title: 部の副題、lead: 導入文（任意）。
// 番号なし・supplement 付きの見出しを発行して目次・PDF ブックマークに載せる
// （章カウンタは進めない。見た目はこのページが担い、見出し自体は apply-yamabook の
// show ルールが描画しない）。
#let part(name, title, lead: none, font: auto) = _standalone-page[
  #heading(level: 1, numbering: none, supplement: _part-supplement)[#name　#title]
  #set align(center + horizon)
  #set par(first-line-indent: 0em, leading: 0.8em)
  #context {
    let f = _resolve-sans(font)
    block[
      #text(font: f, size: 16pt, weight: 600, fill: luma(80))[#name]
      #v(1.4em)
      #text(font: f, size: 20pt, weight: 700)[#title]
      #if lead != none {
        v(2em)
        block(width: 82%, align(left, text(size: 11pt, fill: luma(55), lead)))
      }
    ]
  }
]

// ──────────────────────────────────────────────────────────────
// プリセット層
// 配色の対応: 緑＝章の入口（goal）／青＝定義（definition）／紫＝要点（keypoint）／
//             橙＝誤解への注意（pitfall）／灰＝例題（example）
// apply-yamabook(theme: "mono") のときは全プリセットが無彩色（1色刷り用）になり、
// 種類の区別はタイトル文言が担う。
// ──────────────────────────────────────────────────────────────

#let _palettes = (
  goal: (fill: rgb("#eef8f0"), stroke: rgb("#b8ddc0"), accent: rgb("#2f8f4e")),
  definition: (fill: rgb("#eef4fb"), stroke: rgb("#b6cde8"), accent: rgb("#2f6db0")),
  keypoint: (fill: rgb("#f6f0fb"), stroke: rgb("#d6bfe8"), accent: rgb("#7a4fb0")),
  pitfall: (fill: rgb("#fdf3ec"), stroke: rgb("#f0c9a8"), accent: rgb("#c56a1e")),
  example: (fill: luma(247), stroke: luma(200), accent: luma(90)),
  mono: (fill: luma(248), stroke: luma(185), accent: luma(60)),
)

// テーマ（color / mono）を解決してから callout を組むプリセット共通ラッパー
#let _themed(key, title, body) = context {
  let p = if _yamabook-theme.get() == "mono" { _palettes.mono } else { _palettes.at(key) }
  callout(title, body, fill: p.fill, stroke: p.stroke, accent: p.accent)
}

#let goal(body, title: "この章のねらい") = _themed("goal", title, body)

#let definition(term, body, prefix: "定義：") = _themed("definition", prefix + term, body)

#let keypoint(body, title: "要点") = _themed("keypoint", title, body)

#let pitfall(body, title: "よくある誤解") = _themed("pitfall", title, body)

#let example(title: "例題", body) = _themed("example", title, body)

#let summary(body, title: "まとめ") = ruled-section(title, body)

#let exercises(body, title: "章末問題") = ruled-section(title, body)

// 章末問題内の小見出し
#let ex-group(title, font: auto) = block(above: 0.9em, below: 0.3em)[
  #set par(first-line-indent: 0em)
  #context text(font: _resolve-sans(font), weight: 700, fill: luma(70))[#title]
]
