local M = {}

function M.comment()
	require("Comment").setup({
		padding = true,
		sticky = true,
		mappings = {
			basic = true,
			extra = false,
		},
		toggler = {
			line = "gcc",
			block = "gbc",
		},
		opleader = {
			line = "gc",
			block = "gb",
		},
	})
end

return M

