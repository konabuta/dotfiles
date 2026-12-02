local M = {}

function M.open_blame_revision()
	local buf = vim.api.nvim_get_current_buf()
	local win = vim.api.nvim_get_current_win()
	local path = vim.api.nvim_buf_get_name(buf)
	if vim.bo[buf].buftype ~= "" or path == "" or not require("gitsigns").get_hunks(buf) then
		vim.notify("Git で追跡しているファイルを開いてください。", vim.log.levels.WARN)
		return
	end

	local line = vim.api.nvim_win_get_cursor(win)[1]
	local tick = vim.api.nvim_buf_get_changedtick(buf)
	local contents = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
	if vim.bo[buf].endofline then
		contents = contents .. "\n"
	end

	vim.system(
		{
			"git",
			"--literal-pathspecs",
			"-c",
			"core.quotePath=false",
			"blame",
			"--line-porcelain",
			"-L",
			("%d,%d"):format(line, line),
			"--contents",
			"-",
			"--",
			vim.fs.basename(path),
		},
		{ cwd = vim.fs.dirname(path), stdin = contents, text = true },
		vim.schedule_wrap(function(result)
			if
				vim.api.nvim_get_current_win() ~= win
				or vim.api.nvim_get_current_buf() ~= buf
				or vim.api.nvim_buf_get_changedtick(buf) ~= tick
			then
				return
			end

			local stdout = result.stdout or ""
			local sha, original_line = stdout:match("^(%x+) (%d+)")
			local filename = stdout:match("\nfilename ([^\n]+)")
			if result.code ~= 0 or not filename then
				local error_message = vim.trim(result.stderr or "")
				vim.notify(
					error_message ~= "" and error_message or "この行の履歴を取得できませんでした。",
					vim.log.levels.WARN
				)
				return
			end
			if not sha or not sha:find("[1-9a-f]") then
				vim.notify("この行はまだコミットされていません。", vim.log.levels.WARN)
				return
			end

			require("gitsigns").show(sha .. ":" .. filename, { open = "tabnew" }, function()
				if
					vim.api.nvim_get_current_win() ~= win
					and vim.endswith(vim.api.nvim_buf_get_name(0), "//" .. sha .. ":" .. filename)
				then
					vim.api.nvim_win_set_cursor(0, { tonumber(original_line), 0 })
				end
			end)
		end)
	)
end

return M
