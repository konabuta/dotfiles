local ns = vim.api.nvim_create_namespace("MarkdownCyberdream")

require("cyberdream").setup({
	terminal_colors = false,
	extensions = { default = false, treesitter = true, markdown = true },
})
-- Solarized 読み込み前の標準キャプチャを残し、Cyberdream が継承する色を再現する。
local highlights = require("cyberdream.theme").setup().highlights
for name, default in pairs(vim.api.nvim_get_hl(0, {})) do
	if vim.startswith(name, "@") and not highlights[name] then
		highlights[name] = default
	end
end
for name, highlight in pairs(highlights) do
	vim.api.nvim_set_hl(ns, name, highlight)
end

-- render-markdown は見出しのサインやコード枠の合成色をグローバル定義から作る。
local function refresh_highlights()
	-- Solarized 独自の言語別キャプチャは、Markdown ウィンドウでは親の色を継承する。
	for name in pairs(vim.api.nvim_get_hl(0, {})) do
		local parent = name:match("^(@.+)%.[^.]+$")
		if parent and not highlights[name] then
			vim.api.nvim_set_hl(ns, name, { link = parent })
		end
	end
	for name, highlight in pairs(highlights) do
		if vim.startswith(name, "RenderMarkdown") then
			vim.api.nvim_set_hl(0, name, highlight)
		end
	end
end

local function update_window(win)
	local buf = vim.api.nvim_win_get_buf(win)
	local active = vim.api.nvim_get_hl_ns({ winid = win })
	local ft = vim.bo[buf].filetype
	if ft == "markdown" or vim.startswith(ft, "markdown.") then
		if active ~= ns then
			vim.w[win].before_markdown_hl_ns = active
			vim.api.nvim_win_set_hl_ns(win, ns)
		end
	elseif active == ns then
		vim.api.nvim_win_set_hl_ns(win, vim.w[win].before_markdown_hl_ns or -1)
		vim.w[win].before_markdown_hl_ns = nil
	end
end

local group = vim.api.nvim_create_augroup("MarkdownCyberdream", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = refresh_highlights })
vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter", "WinEnter" }, {
	group = group,
	desc = "Use Cyberdream in windows displaying Markdown",
	callback = function(event)
		for _, win in ipairs(vim.fn.win_findbuf(event.buf)) do
			update_window(win)
		end
	end,
})
