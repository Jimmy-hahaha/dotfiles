-- Terminal. Toggle with <C-\>
--
-- Compiler-error navigation:
--   <leader>tc  read the current terminal buffer into the quickfix list
--   <leader>tn  jump to next entry in quickfix
--   <leader>tp  jump to previous entry
--
-- After `make` or `gcc` prints errors in the terminal, `:copen` (or <leader>tc
-- followed by :copen) turns each `file:line:col: error:` line into a jump.
-- gcc/clang already emit `path:line:col: message`, which is the errorformat
-- Vim uses by default, so no custom efm is needed.

require("toggleterm").setup({
	size = 20,
	open_mapping = [[<c-\>]],
	hide_numbers = true,
	shade_filetypes = {},
	shade_terminals = true,
	shading_factor = 1,
	start_in_insert = true,
	insert_mappings = true,
	persist_size = true,
	direction = "horizontal",
	close_on_exit = true,
	shell = vim.o.shell,
	float_opts = {
		border = "single",
		winblend = 3,
		highlights = {
			border = "Normal",
			background = "Normal",
		},
	},
})

-- ---------------------------------------------------------------------------
-- Terminal -> quickfix
-- ---------------------------------------------------------------------------
local function terminal_to_quickfix()
	local bufnr = vim.api.nvim_get_current_buf()
	if vim.bo[bufnr].buftype ~= "terminal" then
		vim.notify("Not a terminal buffer", vim.log.levels.WARN)
		return
	end
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
	-- Skip empty trailers that terminals like to append.
	while #lines > 0 and lines[#lines]:match("^%s*$") do
		table.remove(lines)
	end
	vim.fn.setqflist({}, " ", { title = "terminal output", lines = lines })
	local n = #vim.fn.getqflist()
	if n == 0 then
		vim.notify("No entries parsed — check the compiler output format", vim.log.levels.WARN)
		return
	end
	vim.cmd("copen")
	vim.notify(("%d quickfix entries"):format(n))
end

vim.keymap.set("n", "<leader>tc", terminal_to_quickfix, { desc = "Terminal output -> quickfix" })
-- Also available straight from terminal-mode so you can grab errors without
-- leaving the terminal.
vim.keymap.set("t", "<leader>tc", function()
	vim.cmd("stopinsert")
	terminal_to_quickfix()
end, { desc = "Terminal output -> quickfix" })

vim.keymap.set("n", "<leader>tn", "<cmd>cnext<cr>", { desc = "Next quickfix entry" })
vim.keymap.set("n", "<leader>tp", "<cmd>cprev<cr>", { desc = "Previous quickfix entry" })
