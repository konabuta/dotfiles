-- Mason が用意したサーバーを優先する。初回起動時に未導入なら Copilot の導入処理に任せる。
local server = vim.fn.exepath("copilot-language-server")

return {
	panel = { enabled = false },
	suggestion = { enabled = true, auto_trigger = true },
	filetypes = { markdown = true, help = true },
	should_attach = function(bufnr)
		local opts = vim.bo[bufnr]
		-- :help のバッファは通常のファイルと異なり、バッファ一覧に載らない。
		return (opts.filetype == "help" and opts.buftype == "help") or (opts.buflisted and opts.buftype == "")
	end,
	server = {
		type = "binary",
		custom_server_filepath = server ~= "" and server or nil,
	},
}
