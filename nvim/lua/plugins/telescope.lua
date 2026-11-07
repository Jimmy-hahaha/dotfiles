-- Fuzzy finding / search
--
-- The base keymaps (<leader>ff/fg/fb/fh/fr) are registered by the plugin spec in
-- lua/plugins/plugins-setup.lua using lazy.nvim's `keys`, so telescope stays
-- lazy-loaded until you actually use one of them.
--
-- Telescope opens in insert mode; press <Esc> to return to normal mode,
-- where j/k move the selection.
--
-- Extensions are loaded defensively: if a plugin isn't installed yet the pcall
-- is skipped instead of breaking startup.
--
-- Keymaps:
--   <leader>ff  find files
--   <leader>fg  live grep   (requires ripgrep)
--   <leader>fb  buffers
--   <leader>fh  help tags
--   <leader>fr  recent files
--   <leader>fs  symbols in buffer (LSP)
--   <leader>fS  workspace symbols
--   <leader>fd  diagnostics
--   <leader>fw  word under cursor
--   <leader>fk  keymaps
--   <leader>fc  commands
--   <leader>gc/gb/gd  git commits / branches / status
--   <leader>fp  projects    (project.nvim)
--   <leader>py  yank history (yanky.nvim)
--   <leader>xT  TODO list   (todo-comments)
--
-- aerial / git_worktree / ui-select extensions are loaded from their own
-- plugin specs (qol.lua / worktree.lua / ui-select.lua). They are NOT in this
-- list: telescope here is lazy-loaded by `keys`, so a pcall at this point runs
-- before those plugins exist and would silently skip them.

local extensions = { "fzf", "projects", "yank_history" }
for _, ext in ipairs(extensions) do
	pcall(function()
		require("telescope").load_extension(ext)
	end)
end

if vim.fn.executable("rg") == 1 then
	pcall(function()
		require("telescope").setup({
			defaults = {
				-- Use ripgrep for grep_string so it respects .gitignore.
				vimgrep_arguments = {
					"rg",
					"--color=never",
					"--no-heading",
					"--with-filename",
					"--line-number",
					"--column",
					"--smart-case",
					"--hidden",
					"--glob=!.git/",
				},
				file_ignore_patterns = { "build/", "%.o$", "%.a$", "%.so$", "compile_commands%.json" },
			},
		})
	end)
end

local map = function(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { desc = desc })
end

map("<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", "Buffer symbols")
map("<leader>fS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", "Workspace symbols")
map("<leader>fd", "<cmd>Telescope diagnostics<cr>", "Diagnostics")
map("<leader>fw", "<cmd>Telescope grep_string<cr>", "Word under cursor")
map("<leader>fk", "<cmd>Telescope keymaps<cr>", "Keymaps")
map("<leader>fc", "<cmd>Telescope commands<cr>", "Commands")

map("<leader>gc", "<cmd>Telescope git_commits<cr>", "Git commits")
map("<leader>gb", "<cmd>Telescope git_branches<cr>", "Git branches")
map("<leader>gd", "<cmd>Telescope git_status<cr>", "Git status")

map("<leader>fp", "<cmd>Telescope projects<cr>", "Projects")
