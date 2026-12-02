require("mason").setup()
require("mason-tool-installer").setup({
	-- 起動時に未導入のツールだけをインストールする。
	run_on_start = true,
	auto_update = false,
	ensure_installed = {
		"lua-language-server",
		"vtsls",
		"eslint-lsp",
		"oxlint",
		"tailwindcss-language-server",
		"css-lsp",
		"rust-analyzer",
		"copilot-language-server",
		"prettier",
		"prettierd",
		"oxfmt",
		"stylua",
		"shfmt",
	},
})

-- 補完と Oil のファイル改名に使う機能を全 LSP クライアントで通知する。
vim.lsp.config("*", {
	capabilities = require("blink.cmp").get_lsp_capabilities({
		workspace = {
			fileOperations = { willRename = true, didRename = true },
		},
	}),
})

-- 診断一覧で使うアイコンを、行番号の左にも表示する。
local icons = Snacks.picker.config.get().icons.diagnostics
local severity = vim.diagnostic.severity
vim.diagnostic.config({
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	virtual_text = { prefix = "●", source = "if_many" },
	signs = {
		text = {
			[severity.ERROR] = icons.Error,
			[severity.WARN] = icons.Warn,
			[severity.INFO] = icons.Info,
			[severity.HINT] = icons.Hint,
		},
	},
})

-- 診断元の表示条件が変わったときは、すでに表示されている診断も更新する。
vim.api.nvim_create_autocmd({ "DiagnosticChanged", "InsertLeave" }, {
	group = vim.api.nvim_create_augroup("ConfigDiagnosticSources", { clear = true }),
	desc = "Refresh diagnostic labels when sources change",
	callback = function(event)
		if vim.api.nvim_get_mode().mode:sub(1, 1) == "i" then
			return
		end

		local sources = {}
		for _, diagnostic in ipairs(vim.diagnostic.get(event.buf)) do
			if diagnostic.source then
				sources[diagnostic.source] = true
			end
		end
		local multiple_sources = vim.tbl_count(sources) > 1
		local buffer = vim.b[event.buf]
		if multiple_sources ~= (buffer.diagnostic_has_multiple_sources == true) then
			buffer.diagnostic_has_multiple_sources = multiple_sources
			vim.diagnostic.show(nil, event.buf)
		end
	end,
})

vim.lsp.enable({
	"eslint",
	"oxlint",
	"lua_ls",
	"cssls",
	"vtsls",
	"tailwindcss",
	"rust_analyzer",
})
