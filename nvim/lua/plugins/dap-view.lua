-- nvim-dap-view — a single-pane debug UI that replaces nvim-dap-ui's floating
-- windows. Kept alongside nvim-dap-ui because dap-ui's REPL/console is still
-- handy; dap-view is what you'll actually look at while stepping.
--
-- Requires Neovim 0.11+ for the main UI, 0.12+ for in-source virtual text
-- (`virtual_text` is a no-op below 0.12).
--
-- Keys:
--   <leader>dv  toggle the debug view
--   <leader>dw  add a watch expression
--
-- Inside the pane: `S` scopes, `W` watches, `B` breakpoints, `T` threads,
-- `R` repl, `g?` for the keymap list.

require("dap-view").setup({
	winbar = {
		show = true,
		-- No "console" section here: the program's stdout goes to dap-ui's
		-- console window so you don't have two terminals fighting for space.
		sections = { "scopes", "watches", "breakpoints", "threads", "repl", "exceptions" },
		default_section = "scopes",
		show_keymap_hints = true,
		-- Clickable play/step/stop buttons on the right of the winbar.
		controls = {
			enabled = false, -- set true if you prefer mouse buttons over <leader>dc/dn/di
			position = "right",
		},
	},

	-- Hover a variable in the source to see its value inline.
	-- Neovim 0.12+; harmless on 0.11.
	virtual_text = {
		enabled = true,
		position = "inline",
	},

	-- Open the pane when a session starts, close it when all sessions end.
	auto_toggle = "keep_terminal",
	follow_tab = true,

	windows = {
		size = 0.25,
		position = "right",
	},

	switchbuf = "usetab,uselast",
})

vim.keymap.set("n", "<leader>dv", "<cmd>DapViewToggle<cr>", { desc = "Toggle debug view" })
vim.keymap.set("n", "<leader>dw", function()
	require("dap-view").add_expr()
end, { desc = "Add watch expression" })
