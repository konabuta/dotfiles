local M = {}

local root_markers = { { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" } }
local last_directory, last_root

local function project_root(path)
	local directory = vim.fs.dirname(path)
	-- カーソル移動で再描画されるたびに、同じ親ディレクトリを探索し直さない。
	if directory ~= last_directory then
		last_directory = directory
		last_root = vim.fs.root(directory, root_markers)
	end
	return last_root
end

local function escape_label(text)
	return (vim.fn.strtrans(text):gsub("%%", "%%%%"))
end

local function project_name()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" or vim.bo.buftype ~= "" then
		return ""
	end

	local root = project_root(path)
	if root == nil or root == vim.fs.normalize(vim.fn.getcwd()) then
		return ""
	end
	return escape_label(vim.fs.basename(root))
end

local function pretty_path()
	local path = vim.api.nvim_buf_get_name(0)
	if vim.bo.buftype == "terminal" then
		return "[Terminal]"
	elseif path == "" then
		return "[No Name]"
	elseif vim.bo.buftype ~= "" then
		return escape_label(vim.fs.basename(path))
	end

	local base = project_root(path) or vim.fn.getcwd()
	return escape_label(vim.fs.relpath(base, path) or vim.fn.fnamemodify(path, ":~"))
end

local function recording_register()
	local register = vim.fn.reg_recording()
	return register == "" and "" or "REC @" .. register
end

function M.setup()
	local lualine = require("lualine")
	lualine.setup({
		options = {
			theme = "auto",
			globalstatus = true,
		},
		sections = {
			lualine_a = { "mode" },
			lualine_b = { "branch" },
			lualine_c = {
				{ project_name, separator = "" },
				{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
				{ pretty_path, padding = { left = 0, right = 1 } },
			},
			lualine_x = { recording_register, "diagnostics", "diff" },
			lualine_y = { "progress" },
			lualine_z = { "location" },
		},
	})

	local group = vim.api.nvim_create_augroup("ConfigStatusline", { clear = true })
	vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
		group = group,
		desc = "Refresh the statusline when macro recording changes",
		callback = function()
			lualine.refresh({ place = { "statusline" } })
		end,
	})
end

return M
