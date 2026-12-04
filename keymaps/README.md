# キーマップを作る

Neovim と Lazygit の設定から、今回の操作をまとめた `keymaps-prd.md` を作ります。内容を確認したら、同じ PRD からキーマップアプリとデスクトップ壁紙を作れます。

## 1. 今の設定から PRD を作る

dotfiles リポジトリを開き、Codex または GitHub Copilot の入力欄に次のように入力します。

```text
keymaps/skills/keymaps-prd/SKILL.md を読んで、今の設定から新しい PRD を作ってください。
```

普段は `$XDG_CONFIG_HOME` または `~/.config` を読みます。適用前の設定を試す場合は、入力に「chezmoi の dot_config を使って」と加えてください。

返された PRD を開いて、キー、モード、使える場面、操作結果、定義元を確認します。生成例の `q` は Oil と package.json プレビューで別々の行に現れます。[生成例](examples/keymaps-prd.md)

## 2. アプリと壁紙を作る

次の例でパスを今回の PRD の保存先に置き換えます。

```text
keymaps/skills/generate-keymaps/SKILL.md の手順で、./今回の作業先/keymaps-prd.md から生成してください。
```

依頼文の末尾に「アプリのみ」または「壁紙のみ」を付けると、同じ PRD から好きな方を先に作れます。省略すると両方を作ります。

| 対象 | 出力 | 必要な環境 |
| --- | --- | --- |
| アプリのみ | Waku の静的ページ。出力先で `npm install`、`npm run build` | Python 3.9 以降、Node.js（22.15 以降の 22 系、24 系、26 系）、npm |
| 壁紙のみ | Retina・Ultrawide の Light・Dark PNG 計4枚 | Python 3.9 以降、Pillow、Menlo または DejaVu Sans Mono などの等幅フォント |
| 両方 | 壁紙のダウンロードリンクを含むアプリ | 上記の両方 |

先にアプリを作った場合は、「この PRD から壁紙のみを、アプリの `public/wallpapers` に生成して」と依頼して再ビルドします。配置された画像のリンクがページに現れます。各回とも生成先には新しいディレクトリを使います。

PRD のひな形は、Inkdrop の計画記入例から要件・フェーズ・依存関係・リスク・複雑度・着手確認を取り出した汎用テンプレートです。キーマップ固有の操作表と検証項目は、PRD スキルが記入時に追加します。[元の記入例](https://github.com/inkdropapp/note-driven-agentic-coding-workflow/blob/596bc5c1d56dabb4122e4774a11296ebe9ff3a3e/commands/plan.md?plain=1#L37-L92) · [テンプレート](skills/keymaps-prd/references/keymaps-prd-template.md) · [記入済みの PRD](examples/keymaps-prd.md)

## 編集するファイル

| 変更したい内容 | 編集元 |
| --- | --- |
| 設定の調査と PRD の作り方 | [PRD スキル](skills/keymaps-prd/SKILL.md) |
| PRD の見出し・記入方法 | [PRD テンプレート](skills/keymaps-prd/references/keymaps-prd-template.md) |
| 実装と成果物の検証 | [生成スキル](skills/generate-keymaps/SKILL.md) |
