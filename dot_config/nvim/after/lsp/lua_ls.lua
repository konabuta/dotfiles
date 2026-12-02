---@type vim.lsp.Config
return {
	on_attach = function(client, bufnr)
		if client:supports_method("textDocument/inlayHint", bufnr) then
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
		end
	end,
	settings = {
		Lua = {
			runtime = {
				version = "LuaJIT",
				path = { "lua/?.lua", "lua/?/init.lua", "?.lua", "?/init.lua" },
			},
			workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
			hint = {
				enable = true,
				paramType = true,
				paramName = "Disable",
				setType = false,
				arrayIndex = "Disable",
			},
			diagnostics = {
				disable = { "incomplete-signature-doc", "trailing-space" },
			},
		},
	},
}
