local group = vim.api.nvim_create_augroup("config-autocmds", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
	group = group,
	callback = function()
		if vim.bo.buftype ~= "nofile" then
			vim.cmd("silent! checktime")
		end
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	desc = "Open gO table of contents in a vertical split",
	group = group,
	pattern = { "help", "markdown", "man" },
	callback = function(a)
		vim.schedule(function()
			if not vim.api.nvim_buf_is_valid(a.buf) then
				return
			end
			local map = vim.api.nvim_buf_call(a.buf, function()
				return vim.fn.maparg("gO", "n", false, true)
			end)
			if map.buffer ~= 1 or map.desc == "Table of contents" then
				return
			end
			local cmd = not map.callback and map.rhs:match("^<[Cc][Mm][Dd]>(.*)<[Cc][Rr]>$")
			if not map.callback and not cmd then
				return
			end
			vim.keymap.set("n", "gO", function()
				if map.callback then
					map.callback()
				else
					vim.cmd(cmd)
				end
				if vim.fn.win_gettype() == "loclist" then
					vim.cmd("wincmd H | vertical resize 40")
					vim.wo.winfixwidth = true
				end
			end, { buffer = a.buf, desc = "Table of contents" })
		end)
	end,
})

-- Delete [No Name] buffers
vim.api.nvim_create_autocmd("BufHidden", {
	group = group,
	callback = function(a)
		if vim.api.nvim_buf_get_name(a.buf) == "" and not vim.bo[a.buf].modified and vim.bo[a.buf].buftype == "" then
			vim.schedule(function()
				pcall(vim.api.nvim_buf_delete, a.buf, {})
			end)
		end
	end,
})
