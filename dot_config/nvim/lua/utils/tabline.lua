local M = {}

local function set_highlights()
	local colors = require("solarized-osaka.colors").setup()
	vim.api.nvim_set_hl(0, "ConfigTabLineActive", { fg = colors.base4, bg = colors.yellow, bold = true })
	vim.api.nvim_set_hl(0, "ConfigTabLineInactive", { fg = colors.base0, bg = colors.base02 })
	vim.api.nvim_set_hl(0, "ConfigTabLineActiveEdge", { fg = colors.yellow, bg = "NONE" })
	vim.api.nvim_set_hl(0, "ConfigTabLineInactiveEdge", { fg = colors.base02, bg = "NONE" })
	vim.api.nvim_set_hl(0, "TabLineFill", { bg = "NONE" })
end

local function buffer_label(buf)
	local modified = vim.bo[buf].modified and "[+] " or ""
	if vim.bo[buf].buftype == "terminal" then
		return modified .. "[Terminal]"
	end

	local path = vim.api.nvim_buf_get_name(buf)
	if path == "" then
		return modified .. "[No Name]"
	end

	local name = vim.fs.basename(path)
	if vim.fn.strchars(name, 1) > 20 then
		name = vim.fn.strcharpart(name, 0, 17, 1) .. "..."
	end

	local icon = require("mini.icons").get("file", path)
	-- ファイル名に含まれる % をタブラインの書式として解釈させない。
	return modified .. icon .. " " .. vim.fn.strtrans(name):gsub("%%", "%%%%")
end

function M.render()
	local active_tab = vim.api.nvim_get_current_tabpage()
	local tabs = {}
	for index, tab in ipairs(vim.api.nvim_list_tabpages()) do
		local win = vim.api.nvim_tabpage_get_win(tab)
		local buf = vim.api.nvim_win_get_buf(win)
		local state = tab == active_tab and "Active" or "Inactive"
		local label_hl = "%#ConfigTabLine" .. state .. "#"
		local edge_hl = "%#ConfigTabLine" .. state .. "Edge#"
		-- 左右に下向きの三角形を置き、台形のタブを作る。
		local left_edge = edge_hl .. "\u{e0ba}"
		local right_edge = edge_hl .. "\u{e0b8}"
		tabs[index] = ("%%%dT%s%s   %s   %s%%T"):format(index, left_edge, label_hl, buffer_label(buf), right_edge)
	end
	return table.concat(tabs) .. "%#TabLineFill#%="
end

function M.setup()
	local group = vim.api.nvim_create_augroup("ConfigTabLine", { clear = true })
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = group,
		desc = "Refresh tabline highlights after changing colorscheme",
		callback = set_highlights,
	})
	set_highlights()

	vim.o.showtabline = 1
	vim.o.tabline = "%!v:lua.require'utils.tabline'.render()"
end

return M
