# キーマップを作る

Neovim と Lazygit の設定から、今回の操作をまとめた `keymaps-prd.md` を作ります。内容を確認したら、同じ PRD からキーマップアプリとデスクトップ壁紙を作れます。

## 1. Codex・GitHub Copilot に配置する

このリポジトリを chezmoi のソースとして取得した環境で、次を実行します。

```sh
mkdir -p ~/.agents/skills ~/.codex/prompts ~/.copilot/skills
chezmoi apply ~/.agents/skills/keymaps-prd ~/.agents/skills/generate-keymaps ~/.codex/prompts/keymaps-prd.md
chezmoi apply ~/.copilot/skills/keymaps-prd ~/.copilot/skills/generate-keymaps
```

Copilot 用の2つのディレクトリは、共通のスキルを指すシンボリックリンクです。セットアップは Copilot にログインする前でも実行できます。[Copilot CLI のスキル配置](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-skills) · [VS Code のスキル配置](https://code.visualstudio.com/docs/agents/reference/agent-skills-reference)

## 2. 今の設定から PRD を作る

使うエージェントの入力欄に、次のように入力します。

| 入力欄 | 入力例 |
| --- | --- |
| GitHub Copilot CLI・VS Code の Copilot Chat（エージェントモード） | `/keymaps-prd 今の設定で作成して` |
| Codex | `$keymaps-prd 今の設定で作成して` |

普段は `$XDG_CONFIG_HOME` または `~/.config` を読みます。適用前の設定を試す場合は、入力に「chezmoi の dot_config を使って」と加えてください。`/prompts:keymaps-prd` を利用できる Codex CLI では、同じ手順をスラッシュコマンドから呼べます。

返された PRD を開いて、キー、モード、使える場面、操作結果、定義元を確認します。生成例の `q` は Oil と package.json プレビューで別々の行に現れます。[生成例](examples/keymaps-prd.md)

## 3. アプリと壁紙を作る

次の例でパスを今回の PRD の保存先に置き換えます。

| 入力欄 | 入力例 |
| --- | --- |
| GitHub Copilot CLI・VS Code の Copilot Chat（エージェントモード） | `/generate-keymaps ./今回の作業先/keymaps-prd.md` |
| Codex | `$generate-keymaps ./今回の作業先/keymaps-prd.md` |

毎回新しい作業先で静的ページと4枚の PNG を作ります。ページから Retina・Ultrawide の Light・Dark 版を開き、文字の読みやすさとキー表記を確認できます。

## 編集するファイル

| 変更したい内容 | 編集元 |
| --- | --- |
| 設定の調査と PRD の作り方 | [PRD スキル](skills/keymaps-prd/SKILL.md) |
| PRD の見出し・記入方法 | [PRD テンプレート](skills/keymaps-prd/references/keymaps-prd-template.md) |
| Codex CLI のスラッシュコマンド | [コマンド](commands/keymaps-prd.md) |
| 実装と成果物の検証 | [生成スキル](skills/generate-keymaps/SKILL.md) |

このフォルダが編集元です。変更後は上の `chezmoi apply` で 両エージェントの読み込み先に反映します。
