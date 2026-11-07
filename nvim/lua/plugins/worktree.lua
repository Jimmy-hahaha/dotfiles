-- git worktrees from inside Neovim.
--
-- Why for C/C++: a half-finished refactor keeps the main checkout dirty and
-- mid-build. A worktree gives you a second directory on its own branch with its
-- own build/ dir, so you can fix a bug and compile it while the refactor sits
-- untouched.
--
-- Keys:
--   <leader>gw  list / switch / delete worktrees  (<CR> switch, <C-d> delete)
--   <leader>gn  create a new worktree
--
-- Works with a normal (non-bare) repo too; creating a worktree then asks for a
-- branch name.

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
