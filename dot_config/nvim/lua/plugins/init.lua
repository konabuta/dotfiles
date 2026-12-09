-- プラグインは vim.pack.add でまとめて登録し、その後グループごとに設定する。
vim.pack.add({
	"https://github.com/brenoprata10/nvim-highlight-colors",
	"https://github.com/folke/todo-comments.nvim",
	"https://github.com/b0o/incline.nvim",
	"https://github.com/craftzdog/solarized-osaka.nvim",
	"https://github.com/scottmckendry/cyberdream.nvim",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/nvim-mini/mini.icons",
	"https://github.com/nvim-mini/mini.pairs",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/rachartier/tiny-cmdline.nvim",
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("^1") },
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/stevearc/oil.nvim",
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
	"https://github.com/lewis6991/gitsigns.nvim",
	{ src = "https://github.com/craftzdog/mini.diff", version = "feat/grouping" },
	"https://github.com/esmuellert/codediff.nvim",
	"https://github.com/linrongbin16/gitlinker.nvim",
	"https://github.com/zbirenbaum/copilot.lua",
})

require("plugins.markdown_theme")
require("plugins.ui")
require("plugins.navigation")
require("plugins.syntax")
require("plugins.completion")
require("plugins.lsp")
require("plugins.formatting")
require("plugins.git")
-- プラグイン用のキーマップは各グループの設定後に読み込む。
require("plugins.keymaps")
