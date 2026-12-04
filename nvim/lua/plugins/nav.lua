require("flash").setup({
	modes = {
		search = { enabled = true },
		char = { enabled = true },
	},
	jump = { nohlsearch = false },
	label = { uppercase = false, rainbow = { enabled = true } },
})

vim.keymap.set({ "n", "x", "o" }, "s", function()
	require("flash").jump()
end, { desc = "Flash jump" })
vim.keymap.set({ "n", "x", "o" }, "<leader>jj", function()
	require("flash").treesitter()
end, { desc = "Flash treesitter select" })

require("rainbow-delimiters.setup").setup({
	highlight = {
		"RainbowDelimiterRed",
		"RainbowDelimiterYellow",
		"RainbowDelimiterBlue",
		"RainbowDelimiterOrange",
		"RainbowDelimiterGreen",
		"RainbowDelimiterViolet",
		"RainbowDelimiterCyan",
	},
})

require("treesj").setup({
	use_default_keymaps = false,
	max_join_length = 150,
})

vim.keymap.set("n", "<leader>cj", function()
	require("treesj").toggle()
end, { desc = "Split/join block" })
vim.keymap.set("n", "<leader>cs", function()
	require("treesj").split()
end, { desc = "Split block" })
vim.keymap.set("n", "<leader>cm", function()
	require("treesj").join()
end, { desc = "Join block" })

