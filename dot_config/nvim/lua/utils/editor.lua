local M = {}

local function file_path()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" or vim.bo.buftype ~= "" then
		vim.notify("ファイルを開いてからコピーしてください。", vim.log.levels.WARN)
		return nil
	end
	return path
end

local function relative_to_cwd(path)
	local cwd = vim.fn.getcwd()
	local prefix = ""
	local relative = vim.fs.relpath(cwd, path)
	for parent in vim.fs.parents(cwd) do
		if relative then
			break
		end
		prefix = prefix .. "../"
		relative = vim.fs.relpath(parent, path)
	end
	return relative and prefix .. relative or path
end

function M.copy_file_location(absolute)
	local path = file_path()
	if not path then
		return
	end

	local location = (absolute and path or relative_to_cwd(path)) .. "#L" .. vim.fn.line(".")
	vim.fn.setreg("+", location, "v")
	vim.notify("コピーしました: " .. location)
end

local code_languages = {
	typescriptreact = "tsx",
	javascriptreact = "jsx",
	typescript = "ts",
	javascript = "js",
	[""] = "text",
}

function M.copy_selection_as_code_block()
	local path = file_path()
	if not path then
		return
	end

	local first = vim.fn.getpos("v")
	local last = vim.fn.getpos(".")
	local lines = vim.fn.getregion(first, last, { type = vim.fn.mode() })
	local language = code_languages[vim.bo.filetype] or vim.bo.filetype
	local filename = vim.json.encode(relative_to_cwd(path))

	-- 選択範囲内にフェンスが含まれても、コードブロックが途中で閉じない長さにする。
	local marker = filename:find("`", 1, true) and "~" or "`"
	local width = 3
	for _, line in ipairs(lines) do
		for run in line:gmatch(marker .. "+") do
			width = math.max(width, #run + 1)
		end
	end
	local fence = string.rep(marker, width)
	local header = ("%s%s filename=%s line=%d"):format(fence, language, filename, math.min(first[2], last[2]))
	table.insert(lines, 1, header)
	table.insert(lines, fence)
	vim.fn.setreg("+", table.concat(lines, "\n"), "v")
	vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "ni", false)
	vim.notify("選択範囲をコードブロックとしてコピーしました。")
end

function M.preview_package_json()
	local current_file = vim.api.nvim_buf_get_name(0)
	local directory = current_file ~= "" and vim.bo.buftype == "" and vim.fs.dirname(current_file) or vim.fn.getcwd()
	local package_json = vim.fs.find("package.json", { path = directory, upward = true, type = "file" })[1]
	if not package_json then
		vim.notify("親ディレクトリに package.json が見つかりません。", vim.log.levels.WARN)
		return
	end

	local buf = vim.fn.bufnr(package_json)
	local lines
	if buf > 0 and vim.api.nvim_buf_is_loaded(buf) then
		lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
	else
		local ok, contents = pcall(vim.fn.readfile, package_json)
		if not ok then
			vim.notify("package.json を読み込めません: " .. package_json, vim.log.levels.WARN)
			return
		end
		lines = contents
	end

	Snacks.win({
		position = "float",
		width = 0.8,
		height = 0.8,
		border = "rounded",
		title = " package.json ",
		scratch_ft = "json",
		text = lines,
		bo = { modifiable = false, readonly = true },
		keys = { q = "close", ["<Esc>"] = "close" },
	})
end

return M
