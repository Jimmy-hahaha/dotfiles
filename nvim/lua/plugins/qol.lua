-- Small quality-of-life plugins. Each one is set up from its own entry in
-- lua/plugins/plugins-setup.lua so the plugin specs stay lazy-loadable.
--
--   project.nvim        auto cd to project root (.git / Makefile / CMakeLists)
--   todo-comments.nvim  highlight TODO FIXME HACK NOTE XXX PERF TEST
--   git-conflict.nvim   merge-conflict actions
--   yanky.nvim          yank history so p doesn't clobber the last yank
--
-- Structural edits of braces/brackets are already covered by nvim-surround
-- (ds / cs / ys), so no separate plugin is needed there.

local M = {}

function M.project()
	require("project_nvim").setup({
		-- project.nvim's "lsp" detector calls `vim.lsp.buf_get_clients()`, which
		-- was removed in Neovim 0.12. With "lsp" in this list, every
		-- BufEnter/LSP event emits:
		--   "vim.lsp.buf_get_clients() is deprecated."
		-- The git + pattern detectors are enough to find a C/C++ project root
		-- (compile_commands.json, CMakeLists.txt, Makefile, .git), so LSP
		-- detection is dropped on purpose.
		detection_methods = { "pattern", "git" },
		patterns = {
			".git",
			"Makefile",
			"makefile",
			"CMakeLists.txt",
			"compile_commands.json",
			"meson.build",
			".clangd",
			".clang-format",
		},
		-- Don't silently cd when you open a file inside another project.
		manual_mode = false,
	})

	local ok = pcall(require, "telescope")
	if ok then
		require("telescope").load_extension("projects")
	end
end

function M.todo()
	require("todo-comments").setup({
		signs = true,
		signs_priority = 8,
		keywords = {
			FIX = { icon = " ", color = "error", alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
			TODO = { icon = " ", color = "info" },
			HACK = { icon = " ", color = "warning" },
			WARN = { icon = " ", color = "warning", alt = { "WARNING", "XXX" } },
			PERF = { icon = " ", color = "default", alt = { "OPTIM", "OPTIMIZE" } },
			NOTE = { icon = " ", color = "hint", alt = { "INFO" } },
			TEST = { icon = " ", color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
		},
	})

	-- Jump keys and the telescope picker are declared in plugins-setup.lua.
end

function M.conflict()
	require("git-conflict").setup({
		default_mappings = true, -- <leader>co / ct / cb / c0 / cc
		disable_diagnostics = true,
		list_opts = { new_window = true },
	})
end

function M.yanky()
	require("yanky").setup({
		ring = {
			history_length = 200,
			storage = "shada", -- survives restarts
		},
		-- p / P keep native behaviour; the history lives behind <leader>p.
		highlight = { on_put = true, on_yank = true, timer = 400 },
	})

	-- Telescope picker over the yank ring. yanky also lazy-registers its
	-- extension on Telescope's `LoadExtension` autocmd, but doing it here keeps
	-- the history picker available the moment yanky itself is loaded.
	local ok, _ = pcall(require, "telescope")
	if ok then
		require("telescope").load_extension("yank_history")
	end

	vim.keymap.set("n", "<leader>py", "<cmd>Telescope yank_history<cr>", { desc = "Yank history" })
end

return M
