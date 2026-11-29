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

-- 「:」の入力欄を横中央、画面の上から20%の位置に表示する。
require("tiny-cmdline").setup({
	position = { x = "50%", y = "20%" },
	native_types = { "/", "?", "@", "=", ">", "-" },
})
