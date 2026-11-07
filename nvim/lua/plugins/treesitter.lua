-- nvim-treesitter (main branch, requires Nvim 0.12+)
--
-- On `main` the plugin only ships parsers + queries. Highlighting, folding and
-- indent are enabled from Neovim itself, so this file wires those up by hand.
--
-- Parsers are installed with :TSInstall / :TSUpdate, or automatically from the
-- list below on the first start.
--
-- External prerequisite: `tree-sitter-cli` must be on $PATH
--   sudo pacman -S tree-sitter-cli

local PARSERS = {
	-- day job
	"c",
	"cpp",
	-- config / tooling
	"lua",
	"vim",
	"vimdoc",
	"query",
	"bash",
	"cmake",
	"make",
	"diff",
	"json",
	"yaml",
	"toml",
	-- very occasional frontend
	"html",
	"css",
	"javascript",
	-- docs
	"markdown",
	"markdown_inline",
}

require("nvim-treesitter").setup({})

-- Install anything missing. No-op for parsers that are already there.
-- Runs async; if tree-sitter-cli is missing it just prints a warning instead of
-- breaking startup.
local ok, err = pcall(function()
	require("nvim-treesitter").install(PARSERS)
end)
if not ok then
	vim.schedule(function()
		vim.notify("treesitter install failed: " .. tostring(err), vim.log.levels.WARN)
	end)
end

-- Highlighting + treesitter folding, per filetype.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function(args)
		pcall(vim.treesitter.start, args.buf)

		-- Treesitter folds. `foldlevel = 99` keeps everything open on open,
		-- which is what you want when reading C/C++ code.
		vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
		vim.wo.foldmethod = "expr"
		vim.wo.foldlevel = 99
	end,
})
