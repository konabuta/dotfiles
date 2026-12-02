local M = {}
local origin
local terminal

function M.open()
	if vim.fn.executable("lazygit") == 0 then
		vim.notify("Lazygit が見つかりません。", vim.log.levels.WARN)
		return
	end
	local root = Snacks.git.get_root() or Snacks.git.get_root(vim.fn.getcwd(0))
	if not root then
		vim.notify("Git リポジトリ内で Lazygit を開いてください。", vim.log.levels.WARN)
		return
	end

	origin = vim.api.nvim_get_current_win()
	terminal = Snacks.lazygit({ cwd = root, env = { DOTFILES_NVIM = vim.v.progpath } })
end

function M.focus_origin()
	if origin and vim.api.nvim_win_is_valid(origin) then
		vim.api.nvim_set_current_win(origin)
		return
	end
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.api.nvim_win_get_config(win).relative == "" then
			vim.api.nvim_set_current_win(win)
			return
		end
	end
end

function M.finish_edit()
	local file = vim.api.nvim_get_current_buf()
	M.focus_origin()
	-- --remote は表示済みのファイルを別ウィンドウで選ぶことがある。
	vim.api.nvim_win_set_buf(0, file)
	if terminal then
		terminal:close()
	end
end

-- Lazygit が展開したファイル名を Fish の argv に渡し、パスをキー入力に埋め込まない。
M.edit_command = table.concat({
	[[fish --no-config -c 'if test -z "$NVIM"; or test -z "$DOTFILES_NVIM"; exec nvim -- $argv; end;]],
	[["$DOTFILES_NVIM" --server "$NVIM" --remote-send "<C-\><C-N><Cmd>lua require(\"utils.lazygit\").focus_origin()<CR>";]],
	[[and "$DOTFILES_NVIM" --server "$NVIM" --remote $argv;]],
	[[and "$DOTFILES_NVIM" --server "$NVIM" --remote-send "<Cmd>lua require(\"utils.lazygit\").finish_edit()<CR>"' -- {{filename}}]],
}, " ")

return M
