-- File explorer. The <leader>e keymap lives in core/keymaps.lua.
require("neo-tree").setup({
	close_if_last_window = false,
	enable_git_status = true,
	enable_diagnostics = true,
	filesystem = {
		follow_current_file = { enabled = true, leave_dirs_open = false },
		hijack_netrw_behavior = "open_default",
	},
	popups = {
		-- Use 'winborder' on Neovim v0.11+
		border_style = "NC",
	},
	source_selector = {
		winbar = false,
		statusline = false,
	},
	window = {
		position = "left",
		width = 40,
	},
})
