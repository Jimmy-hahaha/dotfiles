-- conform.nvim — formatting
--
-- The plugin spec lives in lua/plugins/plugins-setup.lua; this file holds the
-- formatter list and the format-on-save policy.
--
-- Keymaps:
--   <leader>cf  format buffer (normal + visual)
--   <leader>tf  toggle format-on-save for this session
--
-- <leader>f is the telescope "find" group, so formatting lives under
-- <leader>cf ("code format") to avoid shadowing it.
--
-- Formatters are plain executables on $PATH. `:ConformInfo` shows which ones
-- are detected and any errors from the last run.

local conform = require("conform")

conform.setup({
	formatters_by_ft = {
		c = { "clang-format" },
		cpp = { "clang-format" },
		-- Objective-C also goes through clang-format
		objc = { "clang-format" },
		objcpp = { "clang-format" },

		-- Neovim's own config; stylua is the de-facto standard. Install with
		--   pacman -S stylua    (or :MasonInstall stylua)
		lua = { "stylua" },

		cmake = { "cmake_format" },
	},

	-- Format on save, but bail out if the LSP is mid-edit or the formatter is
	-- slow; a hung save is worse than unformatted code.
	format_on_save = function(bufnr)
		if not vim.b[bufnr].format_on_save then
			return nil
		end
		if vim.g.disable_autoformat then
			return nil
		end
		-- Don't fight with huge generated files
		if vim.api.nvim_buf_line_count(bufnr) > 5000 then
			return nil
		end
		return { timeout_ms = 1000, lsp_format = "fallback" }
	end,

	-- `lsp_format = "fallback"` means: if no external formatter is configured
	-- for this filetype, ask the LSP. clangd does NOT implement formatting, so
	-- C/C++ files without clang-format on PATH will simply not be formatted
	-- instead of erroring out.
	default_format_opts = {
		lsp_format = "fallback",
	},

	formatters = {
		-- Use the project's .clang-format when present, else fall back to the
		-- built-in fallback style. -style=file is clang-format's default; it
		-- just makes the intent explicit and gives a sane fallback.
		["clang-format"] = {
			prepend_args = { "-style=file", "--fallback-style=LLVM" },
		},
	},
})

-- Enable format-on-save by default; <leader>tf flips it per session.
vim.b.format_on_save = true

vim.keymap.set("n", "<leader>tf", function()
	vim.g.disable_autoformat = not vim.g.disable_autoformat
	vim.notify("Format on save: " .. (vim.g.disable_autoformat and "OFF" or "ON"))
end, { desc = "Toggle format on save" })

vim.keymap.set({ "n", "v" }, "<leader>cf", function()
	conform.format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })
