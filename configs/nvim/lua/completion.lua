vim.pack.add({
	{
		src = "https://github.com/Saghen/blink.cmp",
		version = vim.version.range('1.*'),
	},
	"https://github.com/rafamadriz/friendly-snippets",
	"https://github.com/kawre/neotab.nvim",
})

require('neotab').setup({
	tabkey = '',
})

local function tabout()
	local pos = vim.api.nvim_win_get_cursor(0)
	local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
	local ok, md = pcall(require('neotab.tab').out, lines, pos)
	if not ok or not md or md.pos <= pos[2] + 1 then return end

	return vim.api.nvim_replace_termcodes(
		'<Cmd>lua require("neotab.utils").set_cursor(' .. md.pos .. ')<CR>',
		true, false, true
	)
end

-- Snippets only expand on <CR>, never while arrowing through the menu.
local no_preview_sources = { snippets = true }

local function move_selection(direction)
	return function(cmp)
		local idx = cmp.get_selected_item_idx()
		local target = (idx or 0) + direction
		local item = cmp.get_items()[target]
		local auto_insert = not (item and no_preview_sources[item.source_id])

		if direction > 0 then
			return cmp.select_next({ auto_insert = auto_insert })
		else
			return cmp.select_prev({ auto_insert = auto_insert })
		end
	end
end

require('blink.cmp').setup({
	keymap = {
		preset = 'none',

		['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation' },
		['<C-e>'] = { 'hide', 'fallback' },

		['<C-j>'] = { 'show', move_selection(1), 'fallback' },
		['<C-k>'] = { 'show', move_selection(-1), 'fallback' },

		['<CR>'] = { 'accept', 'fallback' },

		-- Runs in an <expr> mapping (textlock), so tabout returns keys instead of moving the cursor.
		['<Tab>'] = { 'snippet_forward', tabout, 'fallback' },
		['<S-Tab>'] = { 'snippet_backward', 'fallback' },

		['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
		['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
	},

	cmdline = {
		keymap = {
			preset = 'cmdline',
			['<C-j>'] = { 'show', 'select_next', 'fallback' },
			['<C-k>'] = { 'show', 'select_prev', 'fallback' },
			['<Down>'] = { 'select_next', 'fallback' },
			['<Up>'] = { 'select_prev', 'fallback' },
		},
	},

	appearance = { nerd_font_variant = 'mono' },

	completion = {
		menu = { auto_show = true },
		list = { selection = { preselect = false, auto_insert = false } },
		documentation = { auto_show = true, auto_show_delay_ms = 200 },
	},

	snippets = { preset = 'default' },

	sources = {
		default = { 'lsp', 'path', 'snippets', 'buffer' },
	},

	signature = { enabled = true },

	fuzzy = { implementation = 'prefer_rust_with_warning' },
})
