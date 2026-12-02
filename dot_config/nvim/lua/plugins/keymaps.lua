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

local function goto_implementation()
	local buf = vim.api.nvim_get_current_buf()
	local ft = vim.bo[buf].filetype
	local client = vim.lsp.get_clients({ bufnr = buf, name = "vtsls" })[1]
	if not client or (ft ~= "typescript" and ft ~= "typescriptreact") then
		picker.lsp_implementations()
		return
	end

	local win = vim.api.nvim_get_current_win()
	local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
	client:exec_cmd({
		title = "Go to source definition",
		command = "typescript.goToSourceDefinition",
		arguments = { params.textDocument.uri, params.position },
	}, { bufnr = buf }, function(err, locations)
		if err then
			vim.notify(err.message, vim.log.levels.WARN)
			return
		end
		if vim.api.nvim_get_current_win() ~= win or vim.api.nvim_get_current_buf() ~= buf then
			return
		end

		local items = vim.tbl_map(function(item)
			return { text = item.filename, file = item.filename, pos = { item.lnum, item.col - 1 } }
		end, vim.lsp.util.locations_to_items(locations or {}, client.offset_encoding))
		picker.pick({
			title = "Source definitions",
			items = items,
			format = "file",
			auto_confirm = true,
			jump = { tagstack = true, reuse_win = true },
		})
	end)
end

local function rename_file()
	local buf = vim.api.nvim_get_current_buf()
	local from = vim.api.nvim_buf_get_name(buf)
	if vim.bo[buf].buftype ~= "" or vim.fn.filereadable(from) == 0 then
		vim.notify("保存済みのファイルを開いてください。", vim.log.levels.WARN)
		return
	end

	vim.ui.input({ prompt = "新しいファイル名: ", default = vim.fs.basename(from) }, function(value)
		if not value or value == "" or not vim.api.nvim_buf_is_valid(buf) or vim.api.nvim_buf_get_name(buf) ~= from then
			return
		end
		local to = vim.fs.normalize(value)
		if not to:match("^/") and not to:match("^%a:/") then
			to = vim.fs.normalize(vim.fs.joinpath(vim.fs.dirname(from), to))
		end
		if to == from then
			return
		end
		if vim.bo[buf].modified then
			vim.notify(
				"ファイル名を変更する前に、編集中の内容を保存してください。",
				vim.log.levels.WARN
			)
			return
		end
		if vim.uv.fs_lstat(to) or vim.fn.bufexists(to) == 1 then
			vim.notify("変更先に同名のファイルまたはバッファがあります。", vim.log.levels.WARN)
			return
		end
		Snacks.rename.rename_file({ from = from, to = to })
	end)
end

-- LSP が接続されたバッファで、定義やリファクタリングの操作を使う。
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("ConfigLspKeymaps", { clear = true }),
	desc = "Set LSP keymaps",
	callback = function(event)
		local function map(mode, keys, action, desc)
			vim.keymap.set(mode, keys, action, { buffer = event.buf, desc = desc })
		end

		map("n", "gd", picker.lsp_definitions, "Go to definition")
		map("n", "gD", picker.lsp_declarations, "Go to declaration")
		map("n", "gy", picker.lsp_type_definitions, "Go to type definition")
		map("n", "gr", picker.lsp_references, "List references")
		map("n", "gI", goto_implementation, "Go to implementation or TypeScript source definition")
		map("n", ";c", function()
			picker.lsp_incoming_calls({ auto_confirm = false })
		end, "List incoming calls")
		map("n", "K", vim.lsp.buf.hover, "Show hover documentation")
		map("n", "gK", vim.lsp.buf.signature_help, "Show signature help")
		map("i", "<C-k>", vim.lsp.buf.signature_help, "Show signature help")
		map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Show code actions")
		map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
		map("n", "<leader>cR", rename_file, "Rename file and update imports")
	end,
})

vim.keymap.set("n", "<C-j>", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Go to next diagnostic and show details" })

vim.keymap.set("n", "<leader>f", function()
	require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format current buffer" })

vim.keymap.set("n", "<leader>cl", "<Cmd>checkhealth vim.lsp<CR>", { desc = "Show LSP info" })
