-- cmake-tools.nvim — configure / build / run CMake projects from inside Neovim
--
-- Commands:
--   :CMakeGenerate    configure (creates build/)
--   :CMakeBuild       build
--   :CMakeRun         run the selected executable target
--   :CMakeSelectBuildType / :CMakeSelectKit / :CMakeSelectTarget
--   :CMakeDebug       start the debugger on the selected target (uses nvim-dap)
--   :CMakeSettings    quick menu of everything
--
-- Suggested keymaps are registered lazily on the `cmake` filetype below.

require("cmake-tools").setup({
	cmake_command = "cmake",
	cmake_build_directory = "build",
	cmake_generate_options = { "-DCMAKE_EXPORT_COMPILE_COMMANDS=1" },
	cmake_build_options = {},
	cmake_console_size = 10,
	cmake_show_console = "always",
	cmake_build_type = "Debug",
	cmake_use_preset = true, -- honour CMakePresets.json when present
	cmake_regenerate_on_save = true,
	-- Let clangd find compile_commands.json without a symlink dance.
	cmake_compile_commands = true,
	cmake_compile_commands_link = ".",
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "cmake",
	callback = function(args)
		local o = { buffer = args.buf, silent = true }
		vim.keymap.set("n", "<leader>bg", "<cmd>CMakeGenerate<cr>", vim.tbl_extend("force", o, { desc = "CMake generate" }))
		vim.keymap.set("n", "<leader>bb", "<cmd>CMakeBuild<cr>", vim.tbl_extend("force", o, { desc = "CMake build" }))
		vim.keymap.set("n", "<leader>br", "<cmd>CMakeRun<cr>", vim.tbl_extend("force", o, { desc = "CMake run" }))
		vim.keymap.set("n", "<leader>bd", "<cmd>CMakeDebug<cr>", vim.tbl_extend("force", o, { desc = "CMake debug" }))
		vim.keymap.set("n", "<leader>bs", "<cmd>CMakeSettings<cr>", vim.tbl_extend("force", o, { desc = "CMake settings" }))
	end,
})
