---
name: generate-keymaps
description: 今回の keymaps-prd.md から静的 Waku アプリ、Retina・Ultrawide の壁紙、または両方を生成する。
---

# PRD から成果物を作る

1. 指定された PRD の操作表、入力範囲、表示要件を読む。dotfiles からの依頼なら `keymaps-prd` スキルで今回の PRD を先に作る。操作表の5列は `keymaps-prd` スキルの「操作一覧」の形式に合わせ、用途ごとに `###` 見出しと表を置ける。
2. [生成器](tool/generate.py) をこのスキルからの相対パスで解決する。Python 3.9 以降で次のコマンドを実行する。対象は「アプリのみ」なら `app`、「壁紙のみ」なら `wallpapers`、両方なら `all`。出力先は新しいディレクトリを選ぶ。

   ```sh
   python3 -B <スキルの場所>/tool/generate.py <対象> <今回のPRD> <新しい出力先>
   ```

3. 確認できたリーダーの表示名は `--leader Space` のように渡す。画像を作るときだけ Pillow が必要。既定のフォントは Menlo または DejaVu Sans Mono。`--font` で別の等幅フォントを指定できる。操作表に日本語を含む場合は、PlemolJP など日本語を描画できる等幅フォントを指定する。寸法は PRD に合わせて `--retina 幅 高さ` と `--ultrawide 幅 高さ` で変更する。
4. アプリを作ったときは出力先で `npm install` と `npm run build` を実行し、静的ページの表記・モード・場面を確認する。画像だけなら4枚の PNG と寸法、文字の収まりを確認する。後からアプリに壁紙を追加するときは、そのアプリの `public/wallpapers` に同じ PRD から生成し、再ビルドする。
5. 出力先と確認結果を伝える。PRD が既定の表やレイアウトで表現できない要件を含む場合は、その回の成果物に必要な調整を施し検証する。
