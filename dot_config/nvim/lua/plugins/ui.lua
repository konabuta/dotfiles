-- Vivid の配色を使い、エディターの背景に端末の背景を透かす。
require("solarized-osaka").setup({
	transparent = true,
})
vim.cmd.colorscheme("solarized-osaka-vivid")

-- nvim-web-devicons を使うプラグインにも同じアイコンを提供する。
local icons = require("mini.icons")
icons.setup()
icons.mock_nvim_web_devicons()

require("utils.tabline").setup()
require("utils.statusline").setup()

-- iTerm2 3.7 の Kitty Graphics Protocol には画像データを直接送る。
table.insert(require("snacks.image.terminal").envs(), 1, {
	name = "iterm2",
	terminal = "iterm2",
	supported = true,
	remote = true,
})

-- 検索、通知、編集時の表示に使う Snacks の機能。
require("snacks").setup({
	image = {
		enabled = true,
		formats = { "png", "jpg", "jpeg", "webp", "gif", "bmp", "tiff", "heic", "avif" },
		doc = { enabled = false },
	},
	picker = {
		enabled = true,
		-- 0 件のときも一覧を開き、キー入力が反映されたことが分かるようにする。
		sources = {
			explorer = { hidden = true, ignored = true },
			diagnostics = { show_empty = true },
			notifications = { show_empty = true },
			git_diff = { show_empty = true },
		},
	},
	notifier = { enabled = true, timeout = 5000, top_down = false, height = { max = 0.3 } },
	indent = { enabled = true },
	statuscolumn = { enabled = true },
	words = { enabled = true },
	scroll = { enabled = false },
	lazygit = {
		enabled = true,
		config = { os = { edit = require("utils.lazygit").edit_command } },
		theme = { activeBorderColor = { fg = "WarningMsg", bold = true } },
	},
})
require("utils.words").setup()

-- 各ウィンドウの右上にファイル名を表示し、カーソルの行に重なるときは隠す。
require("incline").setup({
	window = {
		margin = { vertical = 0 },
		overlap = { borders = false },
	},
	hide = { cursorline = "focused_win" },
	render = function(props)
		local path = vim.api.nvim_buf_get_name(props.buf)
		local modified = vim.bo[props.buf].modified and " [+]" or ""
		if path == "" then
			return "[No Name]" .. modified
		end

		local icon, highlight = icons.get("file", path)
		return { { icon, group = highlight }, " ", vim.fn.strtrans(vim.fs.basename(path)), modified }
	end,
})

-- 「:」の入力欄を横中央、画面の上から20%の位置に表示する。
require("tiny-cmdline").setup({
	position = { x = "50%", y = "20%" },
	native_types = { "/", "?", "@", "=", ">", "-" },
})
