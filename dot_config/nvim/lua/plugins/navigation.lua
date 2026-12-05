-- ディレクトリをバッファとして開き、ファイル名の編集を :w で反映する。
require("oil").setup({
	default_file_explorer = true,
	columns = { "icon", "permissions", "size", "mtime" },
	view_options = { show_hidden = true },
	lsp_file_methods = { enabled = true, autosave_changes = true },
	float = { max_width = 200, border = "rounded" },
	preview_win = { update_on_cursor_moved = true },
})

-- Snacks の読み込み表示をファイル編集扱いにせず、次の項目へ移動できるようにする。
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("OilImagePreview", { clear = true }),
	pattern = "image",
	callback = function(event)
		if vim.b[event.buf].oil_preview_buffer then
			vim.bo[event.buf].buftype = "nofile"
		end
	end,
})

-- Oil の一時バッファはパーサーだけ設定されるため、Markdown の表示プラグインに filetype を伝える。
vim.api.nvim_create_autocmd("BufWinEnter", {
	group = vim.api.nvim_create_augroup("OilMarkdownPreview", { clear = true }),
	callback = function(event)
		local buf = vim.bo[event.buf]
		if not vim.w.oil_preview or buf.buftype ~= "nofile" or buf.filetype ~= "" then
			return
		end
		local parser = vim.treesitter.get_parser(event.buf)
		if parser and parser:lang() == "markdown" then
			buf.filetype = "markdown"
		end
	end,
})
