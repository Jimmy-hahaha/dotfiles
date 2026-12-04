require("dap-view").setup({
	winbar = {
		show = true,
		sections = { "scopes", "watches", "breakpoints", "threads", "repl", "exceptions" },
		default_section = "scopes",
		show_keymap_hints = true,
		controls = {
			enabled = false,
			position = "right",
		},
	},

	virtual_text = {
		enabled = true,
		position = "inline",
	},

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

