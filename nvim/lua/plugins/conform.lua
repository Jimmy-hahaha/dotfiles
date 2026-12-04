local conform = require("conform")

conform.setup({
	formatters_by_ft = {
		c = { "clang-format" },
		cpp = { "clang-format" },
		objc = { "clang-format" },
		objcpp = { "clang-format" },

		lua = { "stylua" },

		cmake = { "cmake_format" },
	},

	format_on_save = function(bufnr)
		if not vim.b[bufnr].format_on_save then
			return nil
		end
		if vim.g.disable_autoformat then
			return nil
		end
		if vim.api.nvim_buf_line_count(bufnr) > 5000 then
			return nil
		end
		return { timeout_ms = 1000, lsp_format = "fallback" }
	end,

	default_format_opts = {
		lsp_format = "fallback",
	},

	formatters = {
		["clang-format"] = {
			prepend_args = { "-style=file", "--fallback-style=LLVM" },
		},
	},
})

vim.b.format_on_save = true

vim.keymap.set("n", "<leader>tf", function()
	vim.g.disable_autoformat = not vim.g.disable_autoformat
	vim.notify("Format on save: " .. (vim.g.disable_autoformat and "OFF" or "ON"))
end, { desc = "Toggle format on save" })

vim.keymap.set({ "n", "v" }, "<leader>cf", function()
	conform.format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })

