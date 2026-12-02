local treesitter = require("nvim-treesitter")
treesitter.setup()

-- 未インストールのパーサーをバックグラウンドで準備する。
treesitter.install({
	"astro",
	"bash",
	"c",
	"cmake",
	"cpp",
	"css",
	"diff",
	"fish",
	"gitignore",
	"go",
	"graphql",
	"html",
	"http",
	"java",
	"javascript",
	"jsdoc",
	"json",
	"lua",
	"luadoc",
	"luap",
	"markdown",
	"markdown_inline",
	"php",
	"printf",
	"python",
	"query",
	"regex",
	"rust",
	"scss",
	"sql",
	"svelte",
	"toml",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"xml",
	"yaml",
}, { max_jobs = 6 })

local group = vim.api.nvim_create_augroup("ConfigTreesitter", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
	group = group,
	desc = "Enable Tree-sitter highlighting and indentation",
	callback = function(event)
		local lang = vim.treesitter.language.get_lang(event.match)
		if not lang or not vim.treesitter.language.add(lang) then
			return
		end

		vim.treesitter.start(event.buf, lang)
		-- インデント用クエリがある言語では Tree-sitter に切り替える。
		if vim.treesitter.query.get(lang, "indents") then
			vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

vim.api.nvim_create_autocmd("PackChanged", {
	group = group,
	desc = "Update parsers after updating nvim-treesitter",
	callback = function(event)
		if event.data.spec.name == "nvim-treesitter" and event.data.kind == "update" then
			vim.cmd.TSUpdate()
		end
	end,
})

-- コメントの TODO や FIXME をプラグイン既定の見た目で強調する。
require("todo-comments").setup()

-- 色コードはひとつのプラグインで背景色として表示する。
vim.lsp.document_color.enable(false)

require("nvim-highlight-colors").setup({
	render = "background",
	enable_hex = true,
	enable_rgb = true,
	enable_hsl = true,
	enable_ansi = true,
	enable_xterm256 = true,
	enable_xtermTrueColor = true,
	enable_var_usage = true,
	enable_named_colors = false,
	enable_tailwind = false,
})
