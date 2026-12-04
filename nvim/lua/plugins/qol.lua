local M = {}

function M.project()
	require("project_nvim").setup({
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

end

function M.conflict()
	require("git-conflict").setup({
		default_mappings = true,
		disable_diagnostics = true,
		list_opts = { new_window = true },
	})
end

function M.yanky()
	require("yanky").setup({
		ring = {
			history_length = 200,
			storage = "shada",
		},
		highlight = { on_put = true, on_yank = true, timer = 400 },
	})

	local ok, _ = pcall(require, "telescope")
	if ok then
		require("telescope").load_extension("yank_history")
	end

	vim.keymap.set("n", "<leader>py", "<cmd>Telescope yank_history<cr>", { desc = "Yank history" })
end

return M

