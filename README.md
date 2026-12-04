# dotfiles

このリポジトリでは、macOS で使う `~/.config/` 配下の設定ファイルを Git で管理しています。編集元は [`dot_config/`](dot_config/) です。chezmoi が各ファイルを手元の `~/.config/` に配置し、Neovim や Fish などが読み込みます。

## 管理している設定ファイル

配置先のリンクから、対応するリポジトリ内の設定を開けます。

| ツール | ローカルの配置先 | 管理している内容 |
| --- | --- | --- |
| Neovim | [`~/.config/nvim/`](dot_config/nvim/) | エディターの基本設定、キーマップ、自動コマンド、プラグイン設定。 |
| Fish | [`~/.config/fish/config.fish`](dot_config/private_fish/config.fish) | シェル起動時に読み込むテーマ、エイリアス、開発ツールのパス。 |
| Fish（macOS） | [`~/.config/fish/config-mac.fish`](dot_config/private_fish/config-mac.fish) | Homebrew の環境設定や、`eza`・`bat`・`fzf` の設定。 |
| Fisher | [`~/.config/fish/fish_plugins`](dot_config/private_fish/fish_plugins) | Fisher で管理する Fish プラグインの一覧。 |
| Homebrew | [`~/.config/Brewfile`](dot_config/Brewfile) | macOS で使うコマンド、アプリ、フォントの一覧。 |
| Lazygit | [`~/.config/lazygit/config.yml`](dot_config/lazygit/config.yml) | 差分の delta 表示、マウスと自動フェッチ、Files パネルでの `C`（`git cz`）。 |
| Herdr | [`~/.config/herdr/config.toml`](dot_config/herdr/config.toml) | テーマ、端末表示、サイドバー、ペインやワークスペースの操作キー。 |
| Karabiner-Elements | [`~/.config/karabiner/karabiner.json`](dot_config/private_karabiner/private_karabiner.json) | キーボード入力の割り当てを変えるルール。 |

<a name="neovim-の設定を探す"></a>

<details>
<summary>Neovim の設定を用途別に探す</summary>

| リポジトリ内の場所 | 内容 |
| --- | --- |
| [`init.lua`](dot_config/nvim/init.lua) | 起動時の入口。共通ヘルパー、基本設定、プラグインの順に読み込みます。 |
| [`lua/config/options.lua`](dot_config/nvim/lua/config/options.lua) | 表示、検索、Undo、折りたたみ、メッセージ表示などの設定。 |
| [`lua/config/keymaps.lua`](dot_config/nvim/lua/config/keymaps.lua) | 編集、タブ切り替え、ウィンドウ分割などのキーマップ。 |
| [`lua/config/autocmds.lua`](dot_config/nvim/lua/config/autocmds.lua) | ヤンク時の強調と、操作中のウィンドウのカーソル行表示。 |
| [`lua/config/commands.lua`](dot_config/nvim/lua/config/commands.lua)・[`workarounds.lua`](dot_config/nvim/lua/config/workarounds.lua) | ユーザー定義コマンドや Neovim の回避設定を追加する場所。 |
| [`lua/plugins/`](dot_config/nvim/lua/plugins/) | `init.lua` でプラグインを登録し、`ui.lua` でコマンド入力欄を設定します。プラグイン用のキーは `keymaps.lua` に追加します。 |
| [`lua/plugins/git.lua`](dot_config/nvim/lua/plugins/git.lua) | Git の変更マーク、blame、バッファ内の差分、CodeDiff、`:GitLink` の設定。 |
| [`lua/plugins/ai.lua`](dot_config/nvim/lua/plugins/ai.lua) | GitHub Copilot のインライン補完と対象バッファの設定。 |
| [`lua/utils/init.lua`](dot_config/nvim/lua/utils/init.lua) | 共通ヘルパーを公開する場所。 |
| [`dot_gitignore`](dot_config/nvim/dot_gitignore) | 配置先では `.gitignore` になります。Neovim のプラグインロックファイルをローカルの Git 管理から除外します。 |

</details>

<a name="copilot-を使い始める"></a>

<details>
<summary>Neovim の Copilot 認証と Lazygit の前提ツール</summary>

Neovim で `:Copilot auth` を実行して GitHub アカウントを認証します。挿入モードで候補が表示されたら、`Ctrl+l` で候補全体、`Alt+l` で単語、`Alt+Shift+l` で1行を確定できます。`Alt+]` / `Alt+[` で候補を切り替え、`Ctrl+]` で候補を消します。

macOS では、使用するターミナルが Option を Alt として送るよう設定します。iTerm2 なら **Settings → Profiles → Keys** で使う側の Option キーを **Esc+** に設定します。[iTerm2 のキー設定](https://iterm2.com/3.3/documentation-preferences-profiles-keys.html)

Lazygit で差分を表示するには `delta`（Brewfile の `git-delta`）が必要です。Files パネルの `C` を使うには、`git cz` を実行できるように Commitizen をセットアップします。

</details>

<a name="ローカルの-config-と-github-の連携"></a>

## 設定を適用・更新する

この環境では `~/.local/share/chezmoi/` が Git の作業ディレクトリです。たとえば `dot_config/nvim/init.lua` を編集し、`chezmoi apply ~/.config/nvim/init.lua` を実行すると、その内容が `~/.config/nvim/init.lua` に反映されます。

リポジトリ内の `dot_` は配置先の先頭のドットを、`private_` は所有者だけがアクセスできる権限を表します。設定の編集元は `chezmoi source-path ~/.config/fish/config.fish` のように調べられます。

### 新しい PC に設定を入れる

chezmoi をインストールしたら、次の順でリポジトリを取得し、このリポジトリが管理する `~/.config` の差分を確認してから適用します。

```sh
chezmoi init https://github.com/konabuta/dotfiles.git
chezmoi diff --recursive ~/.config
chezmoi apply ~/.config
```

#### Homebrew のツールも導入する場合

Homebrew が入った Mac では、まず [Brewfile](dot_config/Brewfile) の内容を確認します。Fish や Neovim のほか、GUI アプリやフォントも含まれます。現在の環境で不足している項目は、次のコマンドで確認できます。

```sh
brew bundle check --verbose --file ~/.config/Brewfile
```

一覧のツールをまとめて導入する場合に実行します。

```sh
brew bundle install --file ~/.config/Brewfile
```

#### Fish プラグインを復元する場合

Fish がすでに使える環境なら、設定を配置したあと、この手順から始められます。ターミナルで `fish` を起動し、以下を実行します。初回は Fisher の関数を読み込み、`fisher update` で配置済みの [fish_plugins](dot_config/private_fish/fish_plugins) に従ってプラグインを揃えます。[Fisher 公式ガイド](https://github.com/jorgebucaran/fisher#using-your-fish_plugins-file)

```fish
if not type -q fisher
    curl -fsSL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
end
fisher update
fisher list
```

一覧に `jorgebucaran/fisher`、`ilancosman/tide@v6`、`patrickf1/fzf.fish` が表示されれば復元完了です。

### 手元で変更した設定を GitHub に残す

Neovim の起動設定を変更する例です。次の3コマンドで、管理元を編集し、手元に反映する差分を確認してから適用します。

```sh
chezmoi edit ~/.config/nvim/init.lua
chezmoi diff ~/.config/nvim/init.lua
chezmoi apply ~/.config/nvim/init.lua
```

すでに `~/.config/nvim/init.lua` を直接編集している場合は、上の3コマンドの代わりに `chezmoi add ~/.config/nvim/init.lua` を実行します。ここまでで管理元と配置先の内容がそろいます。この構成では Git のコミットと push は手動です。管理元で `git diff` を読み、変更をコミットして作業中のブランチを GitHub に push します。

```sh
cd ~/.local/share/chezmoi
git status -sb
git diff -- dot_config/nvim/init.lua
git add -- dot_config/nvim/init.lua
git commit -m "Update Neovim startup settings"
git push -u origin HEAD
```

`~/.config/nvim` で別途 `git init` している場合、そこで作ったコミットは配置先だけの履歴です。この dotfiles の PR に含める変更は、上の管理元でコミットします。

別の PC で `main` に入った変更を受け取るときは、管理元の `main` ブランチで `git pull --ff-only` を実行し、`chezmoi diff --recursive ~/.config` で内容を確認してから `chezmoi apply ~/.config` で反映します。

## CI のしくみ

GitHub Actions の **Dotfiles CI** は、`main` 向けの PR を作成・再オープンしたとき、PR のブランチにコミットが追加されたとき、`main` に push されたときに実行されます。**Validate dotfiles** ジョブが Ubuntu 24.04 上で以下の手順を順に実行します。[ワークフローの定義](.github/workflows/ci.yml)

<details>
<summary>各ステップの検証内容と失敗時の調べ方</summary>

| ステップ | 確認すること |
| --- | --- |
| `actions/checkout` | 検証対象のコードをランナーに取得します。リポジトリへの権限は読み取りのみで、認証情報はチェックアウト後の Git 設定に残しません。 |
| **Install check tools** | Fish をパッケージマネージャーから導入し、Neovim 0.12.6 と StyLua 2.6.0 を公式リリースから取得します。2つのバージョンはワークフローの `NEOVIM_VERSION` と `STYLUA_VERSION` で指定しています。 |
| **Check formatting and syntax** | StyLua で Neovim の Lua ファイルの整形を確認します。Fish の2ファイルと Brewfile は構文だけをチェックし、Karabiner の JSON と Herdr の TOML は Python で読み込めることを確認します。 |
| **Start Neovim with a fresh profile** | `dot_config/nvim` を一時ディレクトリにコピーし、設定・データ・状態・キャッシュの場所をすべてその下に切り替えてヘッドレスで起動します。初回の `vim.pack` によるプラグイン導入を通り、起動エラーが出た場合や、設定ファイルで定義した `ss` キーマップが見つからない場合は、ジョブが失敗します。 |

Ubuntu 上で行うため、macOS アプリでの設定の動作、Brewfile のパッケージ導入、端末上の見た目は対象外です。

### 失敗したとき

PR の **Checks** タブで **Validate dotfiles** を開き、最初に失敗したステップのログを読みます。

- **Install check tools** で止まったら、Fish のインストールか、Neovim・StyLua のリリース取得のどちらで失敗したかを確認します。
- **Check formatting and syntax** で止まったら、ログに出たファイルと行番号を確認します。Lua の整形は `stylua --check dot_config/nvim` で手元でも再現できます。
- **Start Neovim with a fresh profile** で止まったら、プラグインの導入ログと Neovim の起動エラーを確認します。エラーが見当たらなければ、`lua/config/keymaps.lua` が読み込まれ、`ss` が登録されるかを確認します。

</details>

<a name="キーマップを作る"></a>

## 関連ツール

Neovim・Lazygit の設定からキーマップのチートシートや壁紙を作成できます。手順とエージェント用スキルは [キーマップ生成ガイド](keymaps/README.md) にまとめています。
