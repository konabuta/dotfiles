local M = {}

local highlighted_buf, highlighted_pattern
local matches = {}

local function word_pattern()
	if vim.bo.buftype ~= "" or vim.g.snacks_words == false or vim.b.snacks_words == false then
		return
	end
	local col = vim.api.nvim_win_get_cursor(0)[2] + 1
	if vim.fn.match(vim.api.nvim_get_current_line():sub(col), [[^\k]]) < 0 then
		return
	end
	return [[\C\<\V]] .. vim.fn.escape(vim.fn.expand("<cword>"), [[\]]) .. [[\>]]
end

local function clear_matches()
	for win, id in pairs(matches) do
		if vim.api.nvim_win_is_valid(win) then
			pcall(vim.fn.matchdelete, id, win)
		end
	end
	matches = {}
	highlighted_buf, highlighted_pattern = nil, nil
end

local function highlight_word()
	local buf = vim.api.nvim_get_current_buf()
	local pattern = not Snacks.words.is_enabled() and word_pattern() or nil
	if buf == highlighted_buf and pattern == highlighted_pattern then
		return
	end

	clear_matches()
	highlighted_buf, highlighted_pattern = buf, pattern
	if pattern then
		for _, win in ipairs(vim.fn.win_findbuf(buf)) do
			matches[win] = vim.fn.matchadd("LspReferenceText", pattern, -1, -1, { window = win })
		end
	end
end

function M.jump(direction)
	if Snacks.words.is_enabled() then
		Snacks.words.jump(direction * vim.v.count1, true)
		return
	end

	local pattern = word_pattern()
	if not pattern then
		return
	end
	local flags = direction < 0 and "bw" or "w"
	for step = 1, vim.v.count1 do
		if vim.fn.search(pattern, flags .. (step == 1 and "s" or "")) == 0 then
			break
		end
	end
	vim.cmd.normal({ "zv", bang = true })
end

function M.setup()
	-- LSP が参照情報を返せないファイルでは、同じ単語をキーワード境界で探す。
	local group = vim.api.nvim_create_augroup("ConfigWordMatches", { clear = true })
	vim.api.nvim_create_autocmd({
		"BufEnter",
		"WinEnter",
		"CursorMoved",
		"CursorMovedI",
		"TextChanged",
		"LspAttach",
		"LspDetach",
	}, { group = group, callback = highlight_word })
	vim.api.nvim_create_autocmd({ "BufLeave", "WinLeave" }, { group = group, callback = clear_matches })
end

return M
