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

local function terminal_to_quickfix()
	local bufnr = vim.api.nvim_get_current_buf()
	if vim.bo[bufnr].buftype ~= "terminal" then
		vim.notify("Not a terminal buffer", vim.log.levels.WARN)
		return
	end
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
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
vim.keymap.set("t", "<leader>tc", function()
	vim.cmd("stopinsert")
	terminal_to_quickfix()
end, { desc = "Terminal output -> quickfix" })

vim.keymap.set("n", "<leader>tn", "<cmd>cnext<cr>", { desc = "Next quickfix entry" })
vim.keymap.set("n", "<leader>tp", "<cmd>cprev<cr>", { desc = "Previous quickfix entry" })

