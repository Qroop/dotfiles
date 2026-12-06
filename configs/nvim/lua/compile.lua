local M = {}

local last = "make -k"
local efm = vim.o.errorformat .. ",%f(%l\\,%c): %t%*[^ ] CS%n: %m"
local state = { buf = nil, job = nil }

local function get_buf()
	if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
		return state.buf
	end
	local buf = vim.api.nvim_create_buf(true, true)
	vim.api.nvim_buf_set_name(buf, "*compilation*")
	vim.bo[buf].buftype = "nofile"
	vim.bo[buf].bufhidden = "hide"
	vim.bo[buf].swapfile = false
	vim.bo[buf].filetype = "compilation"
	vim.bo[buf].modifiable = false
	vim.keymap.set("n", "<CR>", M.jump, { buffer = buf, desc = "Jump to error" })
	vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = buf, desc = "Close" })
	state.buf = buf
	return buf
end

local function show(buf)
	local win = vim.fn.bufwinid(buf)
	if win ~= -1 then
		return win
	end
	local prev = vim.api.nvim_get_current_win()
	vim.cmd("botright 12split")
	win = vim.api.nvim_get_current_win()
	vim.api.nvim_win_set_buf(win, buf)
	vim.wo[win].number = false
	vim.wo[win].relativenumber = false
	vim.wo[win].wrap = false
	vim.api.nvim_set_current_win(prev)
	return win
end

local function append(buf, data)
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end
	local last_line = vim.api.nvim_buf_line_count(buf)
	local win = vim.fn.bufwinid(buf)
	local follow = win ~= -1 and vim.api.nvim_win_get_cursor(win)[1] == last_line
	local lines = vim.tbl_map(function(l)
		return (l:gsub("\r", ""))
	end, data)
	local tail = vim.api.nvim_buf_get_lines(buf, -2, -1, false)[1]
	lines[1] = tail .. lines[1]
	vim.bo[buf].modifiable = true
	vim.api.nvim_buf_set_lines(buf, -2, -1, false, lines)
	vim.bo[buf].modifiable = false
	if follow then
		vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(buf), 0 })
	end
end

local function reset(buf, header)
	vim.bo[buf].modifiable = true
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, { header, "", "" })
	vim.bo[buf].modifiable = false
	local win = vim.fn.bufwinid(buf)
	if win ~= -1 then
		vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(buf), 0 })
	end
end

local function run(cmd)
	if state.job then
		vim.fn.jobstop(state.job)
		state.job = nil
	end
	pcall(vim.cmd, "silent! wall")

	local buf = get_buf()
	show(buf)
	reset(buf, "-*- compilation -*-  " .. cmd .. "  [" .. vim.fn.getcwd() .. "]")

	local job
	job = vim.fn.jobstart({ "sh", "-c", "exec 2>&1\n" .. cmd }, {
		cwd = vim.fn.getcwd(),
		on_stdout = function(_, data)
			if job == state.job then
				append(buf, data)
			end
		end,
		on_exit = function(_, code)
			if job ~= state.job then
				return
			end
			state.job = nil
			vim.schedule(function()
				if not vim.api.nvim_buf_is_valid(buf) then
					return
				end
				local out = vim.api.nvim_buf_get_lines(buf, 2, -1, false)
				local msg = code == 0 and "Compilation finished" or ("Compilation exited abnormally with code " .. code)
				append(buf, { msg, "" })
				vim.fn.setqflist({}, " ", { title = cmd, lines = out, efm = efm })
			end)
		end,
	})
	state.job = job
end

function M.jump()
	local line = vim.api.nvim_get_current_line()
	local item = vim.fn.getqflist({ lines = { line }, efm = efm }).items[1]
	if not item or item.valid ~= 1 or item.bufnr == 0 then
		return
	end
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.api.nvim_win_get_buf(win) ~= state.buf then
			vim.api.nvim_set_current_win(win)
			break
		end
	end
	vim.api.nvim_win_set_buf(0, item.bufnr)
	vim.api.nvim_win_set_cursor(0, { math.max(item.lnum, 1), math.max(item.col - 1, 0) })
end

function M.compile()
	vim.ui.input({ prompt = "Compilation command: ", default = last, completion = "shellcmd" }, function(cmd)
		if not cmd or cmd == "" then
			return
		end
		last = cmd
		run(cmd)
	end)
end

return M
