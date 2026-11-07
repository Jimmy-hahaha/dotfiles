-- aerial.nvim — symbol outline for the current buffer
--
-- Keymaps:
--   <leader>o   toggle outline
--
-- Telescope integration: <leader>fo  symbols in a picker (built-in telescope)
--
-- Note: aerial only fetches symbols once a backend has attached. In headless
-- scripts it needs an explicit refetch; in an interactive session the
-- FileType/LSP attach events drive it. `sync_load()` below makes sure the
-- plugin finishes its setup synchronously so the outline is populated the
-- first time you press <leader>o.

require("aerial").setup({
	-- treesitter is faster and needs no LSP round-trip; clangd is the fallback
	-- for buffers where the tree doesn't parse (heavy macros, generated code).
	backends = { "treesitter", "lsp" },

	layout = {
		max_width = { 40, 0.25 },
		min_width = 20,
		default_direction = "prefer_right",
		placement = "window",
		resize_to_content = true,
	},

	attach_mode = "window",
	-- Don't auto-open; C files are long and a surprise split is annoying.
	open_automatic = false,

	-- C/C++ symbols: functions, structs, enums, typedefs, macros, globals.
	-- The default list omits variables and fields; adding them here makes the
	-- outline usable for quick "where is that global" jumps.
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
	-- Don't wipe the outline when the file has no LSP/treesitter symbols.
	ignore = {
		filetypes = { "neo-tree", "toggleterm", "lazy", "mason", "help" },
	},
})

require("aerial").sync_load()

vim.keymap.set("n", "<leader>o", function()
	require("aerial").toggle({ focus = false })
end, { desc = "Toggle symbol outline" })
