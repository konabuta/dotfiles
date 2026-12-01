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

	if vim.bo[buf].filetype == "oil" then
		local dir = require("oil").get_current_dir(buf)
		local label = dir and vim.fn.fnamemodify(vim.fs.normalize(dir), ":~") or path
		local length = vim.fn.strchars(label, 1)
		if length > 20 then
			label = "..." .. vim.fn.strcharpart(label, length - 17, 17, 1)
		end
		return modified .. vim.fn.strtrans(label)
	end

	local name = vim.fs.basename(path)
	if vim.fn.strchars(name, 1) > 20 then
		name = vim.fn.strcharpart(name, 0, 17, 1) .. "..."
	end

	local icon = require("mini.icons").get("file", path)
	return modified .. icon .. " " .. vim.fn.strtrans(name)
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
		-- パスやファイル名の % をタブラインの書式として解釈させない。
		local label = buffer_label(buf):gsub("%%", "%%%%")
		tabs[index] = ("%%%dT%s%s   %s   %s%%T"):format(index, left_edge, label_hl, label, right_edge)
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
