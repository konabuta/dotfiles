-- プラグインは vim.pack.add でまとめて登録し、その後グループごとに設定する。
vim.pack.add({
	"https://github.com/b0o/incline.nvim",
	"https://github.com/craftzdog/solarized-osaka.nvim",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/nvim-mini/mini.icons",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/rachartier/tiny-cmdline.nvim",
	"https://github.com/stevearc/oil.nvim",
})

require("plugins.ui")
require("plugins.navigation")
require("plugins.syntax")
-- プラグイン用のキーマップは各グループの設定後に読み込む。
require("plugins.keymaps")
