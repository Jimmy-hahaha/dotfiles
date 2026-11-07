-- Editing helpers: Comment.nvim (see plugins-setup.lua for autopairs/surround)
--
-- Keymaps:
--   gcc   toggle line comment
--   gbc   toggle block comment
--   gc    toggle comment on motion/selection (gcip, gc3j, visual gc)
--
-- nvim-autopairs and nvim-surround are configured inline in
-- lua/plugins/plugins-setup.lua because they need no custom logic.
--   nvim-surround: ys{motion}{char}  add,  ds{char}  delete,  cs{old}{new}  change
--                  visual S{char}     wrap selection
--   In C you'll mostly want ysiw) / cs)] / ds" while editing call signatures.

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
