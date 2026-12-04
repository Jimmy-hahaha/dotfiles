local PARSERS = {
	"c",
	"cpp",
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
	"html",
	"css",
	"javascript",
	"markdown",
	"markdown_inline",
}

require("nvim-treesitter").setup({})

local ok, err = pcall(function()
	require("nvim-treesitter").install(PARSERS)
end)
if not ok then
	vim.schedule(function()
		vim.notify("treesitter install failed: " .. tostring(err), vim.log.levels.WARN)
	end)
end

vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function(args)
		pcall(vim.treesitter.start, args.buf)

		vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
		vim.wo.foldmethod = "expr"
		vim.wo.foldlevel = 99
	end,
})

