vim.opt.termguicolors = true

require("bufferline").setup({
	options = {
		number = true,
		close_command = "bd!",
		mouse_enabled = true,
		offsets = {
			{
				filetype = "neo-tree",
				text = "Explorer",
				highlight = "Directory",
				padding = 1,
			},
		},
	},
})

