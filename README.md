# yamabook

A Typst style package for Japanese books, based on the LaTeX `jsbook` layout (via [@preview/js](https://typst.app/universe/package/js)).

LaTeX の `jsbook` 系の組版を Typst で再現するための、和文書籍向けスタイルパッケージです。

## できること

- A4・本文12pt・1行37字・1ページ32行を既定とした版面
- 章（20pt）・節（15pt）・小節（13pt）の見出し体裁
- 中扉（`maketitle`）と奥付（`colophon`）の専用ページ
- 前付け（`frontmatter`）／本編（`mainmatter`）／後付け（`backmatter`）の3部構成
  - ノンブルがローマ数字 → アラビア数字で切り替わる
  - 本編のみ見出し番号と数式番号「(章.連番)」が有効
- 章扉ページは奇数ページに改ページし、柱（running head）も自動で抑制
- 図表番号は「章-章内連番」で自動採番

## 必要環境

- [Typst](https://typst.app/) 0.11 以上（`typst.toml` の `compiler` に合わせてください）
- [@preview/js](https://typst.app/universe/package/js) 0.1.3（依存パッケージ。`typst compile` 時に自動取得）
- 日本語フォント（既定は `Hiragino Mincho ProN` / `Hiragino Kaku Gothic ProN`。`apply-yamabook` の引数で変更可）

## ローカルパッケージとしてインストールして使う

Typst は、パッケージを **データディレクトリ** 下の  
`{data-dir}/typst/packages/{namespace}/{name}/{version}/` に置くと import できます（[Typst Packages の README（Local packages）](https://github.com/typst/packages/blob/main/README.md)）。

`{data-dir}` の目安は次のとおりです。

| OS | 既定の `{data-dir}`（例） |
| --- | --- |
| Linux | `$XDG_DATA_HOME` があればそこ、なければ `~/.local/share` |
| macOS | `~/Library/Application Support` |
| Windows | `%APPDATA%`（例: `C:\Users\<ユーザー名>\AppData\Roaming`） |

実際のパスは環境で異なるため、`typst info` を実行し **Package path** を確認してください。

このリポジトリの一式（`typst.toml`・`lib.typ`・`yamabook.typ`・`template/` など）を、以下のパスにコピーします。

`{data-dir}/typst/packages/local/yamabook/{version}/`

`version` は `typst.toml` の `[package].version`（現状 `0.1.0`）と一致させてください。`local` 名前空間に置くことで、`#import "@local/yamabook:0.1.0"` と `typst init "@local/yamabook:0.1.0"` の両方が動きます。

以下の `0.1.0` は、インストールしたバージョンに読み替えてください。

### Linux（Bash の例）

このリポジトリのルートで実行します。

```bash
VERSION=0.1.0
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/typst/packages/local/yamabook/$VERSION"
mkdir -p "$DEST"
rsync -a --exclude '.git' ./ "$DEST/"
```

### macOS（Bash / zsh の例）

このリポジトリのルートで実行します。

```bash
VERSION=0.1.0
DEST="$HOME/Library/Application Support/typst/packages/local/yamabook/$VERSION"
mkdir -p "$DEST"
rsync -a --exclude '.git' ./ "$DEST/"
```

### Windows（PowerShell の例）

このリポジトリのルートで実行します。

```powershell
$Version = "0.1.0"
$Dest = Join-Path $env:APPDATA "typst\packages\local\yamabook\$Version"
New-Item -ItemType Directory -Force -Path $Dest | Out-Null
Copy-Item -Path (Get-Item .).FullName\* -Destination $Dest -Recurse -Force
# .git を除外したい場合は robocopy などを利用してください。
```

### インストール後の手順（`typst init`）

1. 上記いずれかでパッケージを配置する。
2. 作業用の空ディレクトリで次を実行する。

```bash
typst init "@local/yamabook:0.1.0"
```

3. 生成されたディレクトリへ移動する。

```bash
cd yamabook
```

4. `main.typ` の本文・タイトル・著者などを書き換える。

5. PDF を生成する。

```bash
typst compile main.typ
```

`main.pdf` が生成されます。編集中のプレビューは `typst watch main.typ` を利用できます。

## 使い方（既存 `.typ` から import）

`local` にインストール済みの場合の最小例です。

```typst
#import "@local/yamabook:0.1.0": *

#show: apply-yamabook

#maketitle(
  title: "本のタイトル",
  subtitle: "サブタイトル",
  authors: "著者名",
  publisher: "発行所名",
)

#frontmatter[
  = まえがき
  …
  = 目次
  #outline(title: none, depth: 2)
]

#mainmatter[
  = はじめに
  本文…

  == 節の見出し
  本文…
]

#backmatter[
  = あとがき
  本文…
]

#colophon(
  title: "本のタイトル",
  authors: "著者名",
  publisher: "発行所名",
)
```

## 主な API

`yamabook.typ`（`lib.typ` 経由で再エクスポート）が提供する関数です。

### `apply-yamabook`

書籍全体に適用するメインのスタイル。`#show: apply-yamabook` で適用します。`with(...)` で各種パラメータを上書きできます。

| 引数 | 既定値 | 説明 |
| --- | --- | --- |
| `chars-per-line` | `37` | 1行の文字数（`textwidth = chars-per-line × fontsize`） |
| `lines-per-page` | `32` | 1ページの行数 |
| `paper` | `"a4"` | 用紙サイズ |
| `fontsize` | `12pt` | 本文のフォントサイズ |
| `baselineskip` | `none` | 行送り（`none` のとき `1.73 × fontsize`） |
| `chapter-title-size` | `20pt` | 章見出しの題字サイズ |
| `chapter-prefix-size` | `14pt` | 章見出し上の「第◯章」のサイズ |
| `section-title-size` | `15pt` | 節見出しのサイズ |
| `subsection-title-size` | `13pt` | 小節見出しのサイズ |
| `seriffont` / `seriffont-cjk` | `New Computer Modern` / `Hiragino Mincho ProN` | 本文・明朝体フォント |
| `sansfont` / `sansfont-cjk` | `Arial` / `Hiragino Kaku Gothic ProN` | 見出し・サンセリフフォント |
| `lang` | `"ja"` | 言語 |

### `maketitle(title:, subtitle:, authors:, date:, publisher:, …)`

中扉（タイトルページ）。`subtitle` と `publisher` は省略可。`authors` は文字列または配列（複数の場合は全角空白で連結）。続く裏面は自動で白ページになります。

### `colophon(title:, authors:, edition:, date:, publisher:, printer:, copyright-holder:, copyright-year:, …)`

奥付。`publisher`・`printer` は省略可（`none` のときは行ごと出力されません）。`copyright-holder` を省略すると `authors` が使われ、`copyright-year` を省略すると現在の年が使われます。

### `frontmatter(body)` / `mainmatter(body)` / `backmatter(body)`

3部構成のラッパ。

- `frontmatter` — ノンブル `i, ii, iii…`、見出し・式番号は番号なし
- `mainmatter` — ノンブル `1, 2, 3…`、見出し `1.1`、式番号 `(章.連番)`
- `backmatter` — ノンブルは本編から連続、見出し・式番号は番号なし

## カスタマイズのヒント

- フォント差で見た目が崩れる場合は `apply-yamabook` 呼び出し時に `seriffont`／`sansfont` などを上書き
- 版面（行数・字数）を変えたい場合は `chars-per-line` / `lines-per-page` を調整
- 引用ブロック（`#quote(block: true)[…]`）は薄いグレー背景・角丸で描画されます
- 章ごとに番号付きでない見出しを使いたい場合は `#heading(numbering: none, level: 3)[…]`

## ライセンス

[LICENSE](LICENSE) を参照してください（MIT）。
