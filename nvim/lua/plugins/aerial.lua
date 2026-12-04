require("aerial").setup({
	backends = { "treesitter", "lsp" },

	layout = {
		max_width = { 40, 0.25 },
		min_width = 20,
		default_direction = "prefer_right",
		placement = "window",
		resize_to_content = true,
	},

	attach_mode = "window",
	open_automatic = false,

	filter_kind = {
		"Class",
		"Constructor",
		"Enum",
		"EnumMember",
		"Function",
		"Interface",
		"Module",
		"Method",
		"Struct",
		"TypeParameter",
		"Variable",
		"Constant",
		"Field",
		"Property",
		"Macro",
	},

	highlight_mode = "split_width",
	highlight_closest = true,
	highlight_on_hover = true,
	ignore = {
		filetypes = { "neo-tree", "toggleterm", "lazy", "mason", "help" },
	},
})

require("aerial").sync_load()

vim.keymap.set("n", "<leader>o", function()
	require("aerial").toggle({ focus = false })
end, { desc = "Toggle symbol outline" })

