-- 挿入モードとコマンドラインで括弧や引用符を自動で閉じる。
require("mini.pairs").setup({ modes = { command = true } })

local icons = require("mini.icons")

require("blink.cmp").setup({
	enabled = function()
		return vim.bo.filetype ~= "markdown"
	end,
	keymap = { preset = "enter" },
	completion = {
		accept = { auto_brackets = { enabled = true } },
		documentation = { auto_show = true, auto_show_delay_ms = 200 },
		ghost_text = { enabled = false },
		menu = {
			draw = {
				treesitter = { "lsp" },
				components = {
					kind_icon = {
						text = function(ctx)
							return icons.get("lsp", ctx.kind) .. ctx.icon_gap
						end,
						highlight = function(ctx)
							local _, hl = icons.get("lsp", ctx.kind)
							return { { group = hl, priority = 20000 } }
						end,
					},
				},
			},
		},
	},
	cmdline = {
		completion = {
			list = { selection = { preselect = false } },
			menu = {
				auto_show = function()
					return vim.fn.getcmdtype() == ":"
				end,
			},
			ghost_text = { enabled = false },
		},
	},
})
