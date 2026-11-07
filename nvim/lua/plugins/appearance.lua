-- Look and feel.
--
--   lualine.nvim            statusline (the native one shows almost nothing)
--   indent-blankline (ibl)  indent guides with per-level colors
--
-- Both read colors from the active colorscheme, so they follow catppuccin
-- light/dark automatically.

require("lualine").setup({
	options = {
		theme = "auto",
		globalstatus = true, -- one statusline across all splits
		section_separators = { left = "", right = "" },
		component_separators = { left = "│", right = "│" },
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch", "diff", "diagnostics" },
		lualine_c = {
			{
				"filename",
				path = 1, -- relative path: useful in deep C project trees
				symbols = { modified = " ●", readonly = "", unnamed = "[No Name]" },
			},
		},
		lualine_x = {
			-- Shows the clangd server name once LSP attaches, so you can tell at a
			-- glance whether the buffer is actually being analyzed.
			{
				function()
					local clients = vim.lsp.get_clients({ bufnr = 0 })
					if #clients == 0 then
						return "no-lsp"
					end
					local names = {}
					for _, c in ipairs(clients) do
						names[#names + 1] = c.name
					end
					return table.concat(names, ",")
				end,
				icon = "",
			},
			"filetype",
		},
		lualine_y = { "progress" },
		lualine_z = { "location" },
	},
	inactive_sections = {
		lualine_a = {},
		lualine_b = {},
		lualine_c = { { "filename", path = 1 } },
		lualine_x = { "location" },
		lualine_y = {},
		lualine_z = {},
	},
})

-- Indent guides. `scope` highlights the block the cursor is in, which makes
-- deeply nested if/for chains in C readable at a glance.
require("ibl").setup({
	indent = {
		char = "│",
		tab_char = "│",
	},
	scope = {
		enabled = true,
		show_start = false,
		show_end = false,
	},
	exclude = {
		filetypes = {
			"help",
			"alpha",
			"dashboard",
			"neo-tree",
			"Trouble",
			"trouble",
			"lazy",
			"mason",
			"notify",
			"toggleterm",
			"lspinfo",
		},
	},
})
