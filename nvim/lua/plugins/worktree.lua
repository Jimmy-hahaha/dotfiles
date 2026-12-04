require("git-worktree").setup({})

pcall(function()
	require("telescope").load_extension("git_worktree")
end)

vim.keymap.set("n", "<leader>gw", function()
	require("telescope").extensions.git_worktree.git_worktrees()
end, { desc = "Worktrees (list/switch)" })

vim.keymap.set("n", "<leader>gn", function()
	require("telescope").extensions.git_worktree.create_git_worktree()
end, { desc = "Worktree (create)" })

