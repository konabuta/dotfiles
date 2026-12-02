local util = require("conform.util")
local web = { "oxfmt", "oxfmt_vite_plus", "prettierd", "prettier", stop_after_first = true }
local oxfmt_configs = {
	".oxfmtrc.json",
	".oxfmtrc.jsonc",
	"oxfmt.config.ts",
	"oxfmt.config.mts",
	"oxfmt.config.cts",
	"oxfmt.config.js",
	"oxfmt.config.mjs",
	"oxfmt.config.cjs",
}

-- Vite+ の fmt 設定は、vp 経由で Oxfmt に読み込ませる。
local function vite_plus_root(_, ctx)
	return vim.fs.root(ctx.dirname, function(name, dir)
		if not name:match("^vite%.config%.[cm]?[jt]s$") then
			return false
		end

		local ok, lines = pcall(vim.fn.readfile, vim.fs.joinpath(dir, name))
		if not ok then
			return false
		end
		local config = table.concat(lines, "\n")
		return config:find([=[['"]vite%-plus['"]]=]) ~= nil and config:find([=[[{,]%s*['"]?fmt['"]?%s*:]=]) ~= nil
	end)
end

vim.filetype.add({ extension = { mdx = "markdown.mdx" } })

require("conform").setup({
	formatters_by_ft = {
		javascript = web,
		javascriptreact = web,
		typescript = web,
		typescriptreact = web,
		json = web,
		css = web,
		less = web,
		html = web,
		markdown = web,
		mdx = web,
		["markdown.mdx"] = web,
		yaml = web,
		lua = { "stylua" },
		sh = { "shfmt" },
		fish = { "fish_indent" },
	},
	formatters = {
		oxfmt = { cwd = util.root_file({ oxfmt_configs }), require_cwd = true },
		oxfmt_vite_plus = {
			command = util.from_node_modules("vp"),
			args = { "fmt", "--stdin-filepath", "$FILENAME" },
			stdin = true,
			cwd = vite_plus_root,
			require_cwd = true,
		},
	},
	format_on_save = function(bufnr)
		if vim.b[bufnr].format_on_save_disabled then
			return
		end

		return { timeout_ms = 1000, lsp_format = "fallback" }
	end,
})
