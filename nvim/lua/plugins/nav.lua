-- Navigation and code-reading helpers.
--
--   flash.nvim              jump anywhere with 2 keystrokes (replaces /)
--   rainbow-delimiters      nested brackets in different colors (tree-sitter)
--   treesj                  split / join a nested block or call in one command
--
-- Macro / #ifdef expansion preview:
--   clangd already shows the macro definition on hover (K) and provides
--   `:LspClangdSwitchSourceHeader`. For a real preprocessor dump use
--   :term gcc -E -P file.c, or <leader>ap when a compile_commands.json exists.

-- ---------------------------------------------------------------------------
-- flash.nvim
-- ---------------------------------------------------------------------------
require("flash").setup({
	-- `s` jumps to any visible match of the next characters typed.
	-- f/F/t/T get the same treatment automatically (label mode).
	modes = {
		search = { enabled = true },
		char = { enabled = true },
	},
	-- Don't hijack j/k; the default is to label jumps, which is what we want.
	jump = { nohlsearch = false },
	label = { uppercase = false, rainbow = { enabled = true } },
})

-- Only `s` is remapped. `S` (substitute line), `r` (replace char), `R` (replace
-- mode) and `f/F/t/T` keep their native behaviour — flash's char mode already
-- enhances f/F/t/T with labels without stealing the keys.
vim.keymap.set({ "n", "x", "o" }, "s", function()
	require("flash").jump()
end, { desc = "Flash jump" })
vim.keymap.set({ "n", "x", "o" }, "<leader>jj", function()
	require("flash").treesitter()
end, { desc = "Flash treesitter select" })

-- ---------------------------------------------------------------------------
-- rainbow-delimiters (tree-sitter based, needs the c/cpp parsers we installed)
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- treesj — turn a one-liner into a multi-line block and back
--   <leader>cj  toggle split/join
--   <leader>cs  split
--   <leader>cm  join
-- ---------------------------------------------------------------------------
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
