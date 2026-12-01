-- プラグインを使うキーマップはここに追加する。

-- カーソル下の単語の出現箇所へ移動する。
local words = require("utils.words")
vim.keymap.set("n", "]]", function()
	words.jump(1)
end, { desc = "Jump to next word occurrence" })
vim.keymap.set("n", "[[", function()
	words.jump(-1)
end, { desc = "Jump to previous word occurrence" })

-- 検索と一覧表示に使う Snacks Picker のキーマップ。
local picker = Snacks.picker
vim.keymap.set("n", ";f", function()
	picker.files({ hidden = true })
end, { desc = "Find files including hidden files" })
vim.keymap.set("n", ";r", function()
	picker.grep({ hidden = true })
end, { desc = "Search text including hidden files" })
vim.keymap.set("n", ";;", picker.resume, { desc = "Resume last picker" })
vim.keymap.set("n", "\\\\", function()
	picker.buffers({ confirm = { action = "jump", cmd = "drop" } })
end, { desc = "Find open buffers" })
vim.keymap.set("n", ";e", picker.diagnostics, { desc = "List diagnostics" })
vim.keymap.set("n", ";n", picker.notifications, { desc = "Show notification history" })
vim.keymap.set("n", ";h", function()
	local root = Snacks.git.get_root(vim.fn.getcwd(0)) or Snacks.git.get_root()
	if not root then
		vim.notify(
			"Git の変更箇所を表示するには、Git リポジトリ内のファイルを開いてください。",
			vim.log.levels.WARN
		)
		return
	end
	picker.git_diff({ cwd = root })
end, { desc = "List Git hunks" })

-- Oil をプレビュー付きで開き、Oil 内だけで h と q を使う。
local oil = require("oil")
vim.keymap.set("n", "sf", function()
	oil.open_float(nil, { preview = {} })
end, { desc = "Open Oil with preview" })

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("ConfigOilKeymaps", { clear = true }),
	pattern = "oil",
	desc = "Set Oil navigation keymaps",
	callback = function(event)
		vim.keymap.set("n", "h", oil.open, { buffer = event.buf, desc = "Open parent directory in Oil" })
		vim.keymap.set("n", "q", oil.close, { buffer = event.buf, desc = "Close Oil" })
	end,
})
