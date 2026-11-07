-- Let nvim reuse telescope's pickers for `vim.ui.select` (used by clangd's
-- code actions, LSP rename preview, dap's adapter chooser, etc.).
-- Without this those prompts fall back to the bare command line.
pcall(function()
	require("telescope").load_extension("ui-select")
end)

-- The rest of telescope's config lives in lua/plugins/telescope.lua.
