local function map(suffix, rhs, desc)
	vim.keymap.set('n', '<leader>b' .. suffix, rhs, { desc = desc })
end

map('n', '<Cmd>bnext<CR>', 'Next buffer')
map('p', '<Cmd>bprevious<CR>', 'Previous buffer')
map('l', '<Cmd>b#<CR>', 'Last accessed buffer')
map('N', '<Cmd>enew<CR>', 'New buffer')
map('d', '<Cmd>bdelete<CR>', 'Delete buffer')
map('D', '<Cmd>bdelete!<CR>', 'Delete buffer (discard changes)')

map('o', function()
	local current = vim.api.nvim_get_current_buf()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= current and vim.bo[buf].buflisted and not vim.bo[buf].modified then
			vim.api.nvim_buf_delete(buf, {})
		end
	end
end, 'Delete other buffers')
