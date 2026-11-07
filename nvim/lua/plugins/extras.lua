-- C/C++ additions on top of the existing config.
--
--   grug-far.nvim   project-wide search & replace (ripgrep, undo-able)
--   <leader>cv      switch source <-> header (clangd's built-in command)

return {
	-- ------------------------------------------------------------------
	-- grug-far.nvim — project-wide search & replace (spectre.nvim 的替代品)
	--
	-- <leader>sr  打开面板：填 search / replace，按 <localleader>r 全部替换，
	--             <localleader>f 逐个确认，<localleader>s 保存为 quickfix
	-- 纯 Lua 无外部依赖，使用 ripgrep，支持 .gitignore + 撤销全部改动。
	-- ------------------------------------------------------------------
	{
		"MagicDuck/grug-far.nvim",
		cmd = "GrugFar",
		keys = {
			{
				"<leader>sr",
				function()
					require("grug-far").open({ transient = true })
				end,
				desc = "Search & replace (project)",
			},
			{
				"<leader>sw",
				function()
					require("grug-far").open({
						transient = true,
						prefills = { searchString = vim.fn.expand("<cword>") },
					})
				end,
				desc = "Replace word under cursor",
			},
		},
		opts = {
			-- 把替换结果回填到 quickfix，方便审阅
			replaceAdditionalArgs = "--multiline",
			headerMaxWidth = 80,
		},
	},

	-- ------------------------------------------------------------------
	-- source <-> header switch (clangd ships this command for free)
	--
	-- clangd's client command is only registered on buffers where clangd
	-- attached, so the mapping is a no-op guard instead of a hard error.
	-- ------------------------------------------------------------------
	{
		"neovim/nvim-lspconfig",
		init = function()
			vim.keymap.set({ "n" }, "<leader>cv", function()
				if vim.bo.filetype ~= "c" and vim.bo.filetype ~= "cpp" then
					vim.notify("not a C/C++ buffer", vim.log.levels.WARN)
					return
				end
				local ok, err = pcall(vim.cmd, "LspClangdSwitchSourceHeader")
				if not ok then
					vim.notify("switch failed: " .. tostring(err), vim.log.levels.WARN)
				end
			end, { desc = "Switch source/header" })
		end,
	},
}
