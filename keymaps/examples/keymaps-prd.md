# Keymaps PRD

## 依頼原文・関連資料

> いまある dotfile から keymap アプリおよびwallpaper画像を生成するハーネス(skill, command, など) を作成せよ

- 関連資料：[ハーネスの要件をまとめた Issue #12](https://github.com/konabuta/dotfiles/issues/12)

## 要件の整理

Neovim で編集中に、やりたい操作から押すキーを引けるようにする。ブラウザでは詳細を調べ、デスクトップでは壁紙を見て操作に戻れることを目標にする。

## 入力と対象範囲

設定ルートは `~/.config`。`nvim/init.lua` から `config.options`、`config.keymaps`、`plugins` を経て `plugins.keymaps` に到達する。`nvim/lua/config/options.lua:2` と同ファイル4行目で Leader・LocalLeader は Space。以下の定義元は設定ルート相対。明示された割り当てと、組み込み操作の動作を上書きしたものを含める。

## 操作一覧

以下の81件を英語の操作名で表示する。Normal / Visual は両モードに適用される。

| キー | モード | 場面 | 操作結果 | 定義元（ファイルと行） |
| --- | --- | --- | --- | --- |
| `<leader>ss` | Normal | Global | Split horizontally | `nvim/lua/config/keymaps.lua:4` |
| `<leader>sv` | Normal | Global | Split vertically | `nvim/lua/config/keymaps.lua:6` |
| `<leader>h` | Normal | Global | Focus left window | `nvim/lua/config/keymaps.lua:8` |
| `<leader>k` | Normal | Global | Focus upper window | `nvim/lua/config/keymaps.lua:9` |
| `<leader>l` | Normal | Global | Focus right window | `nvim/lua/config/keymaps.lua:10` |
| `x` | Normal / Visual | Global | Delete without yanking | `nvim/lua/config/keymaps.lua:13` |
| `<leader>d` | Normal / Visual | Global | Delete without yanking | `nvim/lua/config/keymaps.lua:14` |
| `<leader>c` | Normal / Visual | Global | Change without yanking | `nvim/lua/config/keymaps.lua:15` |
| `<leader>p` | Normal | Global | Paste without changing the yank register | `nvim/lua/config/keymaps.lua:16` |
| `<leader>p` | Visual | Global | Replace selection without changing the yank register | `nvim/lua/config/keymaps.lua:17` |
| `dw` | Normal | Global | Delete backward by one word without yanking | `nvim/lua/config/keymaps.lua:18` |
| `+` | Normal / Visual | Global | Increment number | `nvim/lua/config/keymaps.lua:21` |
| `-` | Normal / Visual | Global | Decrement number | `nvim/lua/config/keymaps.lua:22` |
| `<C-a>` | Normal | Global | Select entire buffer | `nvim/lua/config/keymaps.lua:23` |
| `te` | Normal | Global | Open a new tab | `nvim/lua/config/keymaps.lua:26` |
| `tc` | Normal | Global | Close the current tab | `nvim/lua/config/keymaps.lua:27` |
| `<Tab>` | Normal | Global | Go to next tab | `nvim/lua/config/keymaps.lua:28` |
| `<S-Tab>` | Normal | Global | Go to previous tab | `nvim/lua/config/keymaps.lua:29` |
| `ss` | Normal | Global | Split horizontally | `nvim/lua/config/keymaps.lua:32` |
| `sv` | Normal | Global | Split vertically | `nvim/lua/config/keymaps.lua:33` |
| `sh` | Normal | Global | Focus left window | `nvim/lua/config/keymaps.lua:34` |
| `sj` | Normal | Global | Focus lower window | `nvim/lua/config/keymaps.lua:35` |
| `sk` | Normal | Global | Focus upper window | `nvim/lua/config/keymaps.lua:36` |
| `sl` | Normal | Global | Focus right window | `nvim/lua/config/keymaps.lua:37` |
| `<C-m>` | Normal | Global | Jump forward in the jump list | `nvim/lua/config/keymaps.lua:39` |
| `<leader>o` | Normal | Global | Open line below without continuing comment | `nvim/lua/config/keymaps.lua:42` |
| `<leader>O` | Normal | Global | Open line above without continuing comment | `nvim/lua/config/keymaps.lua:43` |
| `<leader>bd` | Normal | Global | Close hidden buffers without unsaved changes | `nvim/lua/config/keymaps.lua:46` |
| `<leader>yf` | Normal | Global | Copy relative file path and line | `nvim/lua/config/keymaps.lua:56` |
| `<leader>yp` | Normal | Global | Copy absolute file path and line | `nvim/lua/config/keymaps.lua:59` |
| `<leader>cc` | Visual | Global | Copy selection as Markdown code block | `nvim/lua/config/keymaps.lua:62` |
| `]]` | Normal | Global | Jump to next word occurrence | `nvim/lua/plugins/keymaps.lua:5` |
| `[[` | Normal | Global | Jump to previous word occurrence | `nvim/lua/plugins/keymaps.lua:8` |
| `;f` | Normal | Global | Find files including hidden files | `nvim/lua/plugins/keymaps.lua:14` |
| `;r` | Normal | Global | Search text including hidden files | `nvim/lua/plugins/keymaps.lua:17` |
| `;;` | Normal | Global | Resume last picker | `nvim/lua/plugins/keymaps.lua:20` |
| `\\` | Normal | Global | Find open buffers | `nvim/lua/plugins/keymaps.lua:21` |
| `;e` | Normal | Global | List diagnostics | `nvim/lua/plugins/keymaps.lua:24` |
| `;n` | Normal | Global | Show notification history | `nvim/lua/plugins/keymaps.lua:25` |
| `;h` | Normal | Global | List Git hunks | `nvim/lua/plugins/keymaps.lua:26` |
| `sf` | Normal | Global | Open Oil with preview | `nvim/lua/plugins/keymaps.lua:40` |
| `h` | Normal | Oil buffer | Open parent directory in Oil | `nvim/lua/plugins/keymaps.lua:49` |
| `q` | Normal | Oil buffer | Close Oil | `nvim/lua/plugins/keymaps.lua:50` |
| `gd` | Normal | LSP (except Copilot) | Go to definition | `nvim/lua/plugins/keymaps.lua:139` |
| `gD` | Normal | LSP (except Copilot) | Go to declaration | `nvim/lua/plugins/keymaps.lua:140` |
| `gy` | Normal | LSP (except Copilot) | Go to type definition | `nvim/lua/plugins/keymaps.lua:141` |
| `gr` | Normal | LSP (except Copilot) | List references | `nvim/lua/plugins/keymaps.lua:142` |
| `gI` | Normal | LSP (except Copilot) | Go to implementation or TypeScript source definition | `nvim/lua/plugins/keymaps.lua:143` |
| `;c` | Normal | LSP (except Copilot) | List incoming calls | `nvim/lua/plugins/keymaps.lua:144` |
| `K` | Normal | LSP (except Copilot) | Show hover documentation | `nvim/lua/plugins/keymaps.lua:147` |
| `gK` | Normal | LSP (except Copilot) | Show signature help | `nvim/lua/plugins/keymaps.lua:148` |
| `<C-k>` | Insert | LSP (except Copilot) | Show signature help | `nvim/lua/plugins/keymaps.lua:149` |
| `<leader>ca` | Normal / Visual | LSP (except Copilot) | Show code actions | `nvim/lua/plugins/keymaps.lua:150` |
| `<leader>cr` | Normal | LSP (except Copilot) | Rename symbol | `nvim/lua/plugins/keymaps.lua:151` |
| `<leader>cR` | Normal | LSP (except Copilot) | Rename file and update imports | `nvim/lua/plugins/keymaps.lua:152` |
| `<C-j>` | Normal | Global | Go to next diagnostic and show details | `nvim/lua/plugins/keymaps.lua:156` |
| `<leader>f` | Normal | Global | Format current buffer | `nvim/lua/plugins/keymaps.lua:160` |
| `<leader>cl` | Normal | Global | Show LSP info | `nvim/lua/plugins/keymaps.lua:164` |
| `<leader>gb` | Normal | Global | Blame current line | `nvim/lua/plugins/keymaps.lua:168` |
| `<leader>gB` | Normal | Global | Blame current buffer | `nvim/lua/plugins/keymaps.lua:169` |
| `<leader>go` | Normal | Global | Open file at blamed commit | `nvim/lua/plugins/keymaps.lua:170` |
| `<leader>gs` | Normal | Global | Stage or unstage current buffer | `nvim/lua/plugins/keymaps.lua:171` |
| `<leader>gh` | Normal | Global | Stage or unstage current hunk | `nvim/lua/plugins/keymaps.lua:179` |
| `<leader>gd` | Normal | Global | Toggle inline Git diff | `nvim/lua/plugins/keymaps.lua:181` |
| `]c` | Normal | Global | Jump to next change | `nvim/lua/plugins/keymaps.lua:182` |
| `[c` | Normal | Global | Jump to previous change | `nvim/lua/plugins/keymaps.lua:185` |
| `<leader>dv` | Normal | Global | Toggle side-by-side Git diff | `nvim/lua/plugins/keymaps.lua:189` |
| `<leader>dh` | Normal | Global | Show current file history | `nvim/lua/plugins/keymaps.lua:190` |
| `<leader>dH` | Normal | Global | Show Git repository history | `nvim/lua/plugins/keymaps.lua:191` |
| `;g` | Normal | Global | Open Lazygit | `nvim/lua/plugins/keymaps.lua:192` |
| `<leader>j` | Normal | Global | Preview project package.json | `nvim/lua/plugins/keymaps.lua:206` |
| `<C-l>` | Insert | Copilot suggestion | Accept suggestion | `nvim/lua/plugins/keymaps.lua:197` |
| `<M-l>` | Insert | Copilot suggestion | Accept word | `nvim/lua/plugins/keymaps.lua:198` |
| `<M-S-l>` | Insert | Copilot suggestion | Accept line | `nvim/lua/plugins/keymaps.lua:199` |
| `<M-]>` | Insert | Copilot suggestion | Next suggestion | `nvim/lua/plugins/keymaps.lua:200` |
| `<M-[>` | Insert | Copilot suggestion | Previous suggestion | `nvim/lua/plugins/keymaps.lua:201` |
| `<C-]>` | Insert | Copilot suggestion | Dismiss suggestion | `nvim/lua/plugins/keymaps.lua:202` |
| `q` | Normal | package.json preview | Close preview | `nvim/lua/utils/editor.lua:105` |
| `<Esc>` | Normal | package.json preview | Close preview | `nvim/lua/utils/editor.lua:105` |
| `e` | Lazygit | Embedded Lazygit | Open the selected file in the originating Neovim split | `nvim/lua/plugins/ui.lua:33` |
| `C` | Lazygit | Files panel | Commit with Commitizen (git cz) | `lazygit/config.yml:13` |

## 成果物とユーザー操作

Waku の静的な `/` に用途別の表を置く。たとえばタブを閉じたい人はタブ操作の表で `tc` を見つけ、Normal モードで t、c と続けて押す。キーキャップは順次入力と修飾キーの同時押しを区別する。ページから Retina（3024 × 1964）・Ultrawide（5986 × 2506）の Light と Dark を選び、PNG を保存できる。壁紙とページは同じキー一覧を使う。

## 実装フェーズ

1. **操作表を確定する。** 下記の受け入れ条件に沿って、キー・モード・場面・定義元を照合する。
2. **アプリを作る。** 確定した表を Waku の静的ページにし、通常モードとビジュアルモードの貼り付けを画面で区別できるか確認する。
3. **壁紙を作る。** 同じ表から4枚の PNG を生成し、それぞれの寸法と行末を確認する。アプリと一緒に配布するときはダウンロードリンクからも4枚を開く。

## 依存関係

アプリ生成には確定した操作表、Python、Node.js と npm が必要。壁紙生成には同じ操作表、Python、Pillow と等幅フォントが必要。操作表が確定すれば、アプリと壁紙は任意の順で生成できる。

## リスク

| 重要度 | 起こり得る問題 | 対処・検証方法 |
| --- | --- | --- |
| 高 | 同じキーを一行にまとめると、Oil とプレビューのどちらで閉じる操作か判断できない | 両方の q を場面別に表示し、各定義元と照合する |
| 中 | 長い操作名が Retina 壁紙の列幅を超える | 実寸で4枚を開き、折り返しと右端を確認する |

## 複雑度と見積もり

全体は中。ページと PNG は同じ操作表を使える一方、LSP 接続時やプレビュー内の操作は画面ごとの照合が必要になる。

## 決定事項・未解決事項

LSP 行は Copilot 以外の LSP が接続したバッファに適用する。`gI` は vtsls が付いた TypeScript / TSX ではソース定義へ移動する。埋め込み Lazygit の `e` は編集コマンドの上書き（`nvim/lua/utils/lazygit.lua:44`）として含める。blink.cmp のプリセットと mini.diff の空文字による無効化は操作一覧の対象外。

## 仮定・その根拠

依頼ではアプリと壁紙の生成を指定している。壁紙の枚数・寸法・配色は依頼原文に指定がないため、この例では [PRD スキルの既定値](../skills/keymaps-prd/SKILL.md) を採用し、Retina・Ultrawide の Light・Dark 版を計4枚作る。

## 受け入れ条件

- [ ] 新しい作業先で、この PRD を使ってページと壁紙を初期実装できる。
- [ ] ページと壁紙をこの表と突き合わせ、モード、場面、大文字小文字、バッファ一覧の2回のバックスラッシュを確認する。
- [ ] Oil の `q` とマニフェストプレビューの `q` がそれぞれの場面で見つかる。
- [ ] 生成済みプロジェクトを個人の設定なしでビルドできる。
- [ ] 4枚の画像を開き、寸法、Light・Dark の可読性、行末の文字の収まりを確認する。

## 着手確認

PRD レビュー待ち。操作表と出力寸法を確認したら、今回の PRD を指定してアプリ・壁紙・両方のいずれかの生成を依頼する。
