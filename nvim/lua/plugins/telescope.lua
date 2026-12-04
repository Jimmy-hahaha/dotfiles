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

