-- ユーザー定義コマンドはここに追加する。

vim.api.nvim_create_user_command("ToggleFormatter", function()
	vim.b.format_on_save_disabled = not vim.b.format_on_save_disabled
	local state = vim.b.format_on_save_disabled and "オフ" or "オン"
	vim.notify("このバッファの保存時整形を" .. state .. "にしました。", vim.log.levels.INFO)
end, { desc = "Toggle format on save for the current buffer" })
