local javascript_typescript = {
	updateImportsOnFileMove = { enabled = "always" },
	suggest = { completeFunctionCalls = true },
	inlayHints = {
		parameterNames = { enabled = "literals" },
		parameterTypes = { enabled = true },
		variableTypes = { enabled = false },
	},
}

---@type vim.lsp.Config
return {
	on_attach = function(client, bufnr)
		if client:supports_method("textDocument/inlayHint", bufnr) then
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
		end
	end,
	settings = {
		vtsls = {
			autoUseWorkspaceTsdk = true,
			experimental = {
				completion = { enableServerSideFuzzyMatch = true },
				maxInlayHintLength = 30,
			},
		},
		javascript = javascript_typescript,
		typescript = javascript_typescript,
	},
}
