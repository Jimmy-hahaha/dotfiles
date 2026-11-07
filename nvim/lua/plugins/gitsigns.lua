-- gitsigns.nvim — hunk markers in the sign column
--
-- Keymaps (buffer-local, set once the plugin attaches):
--   ]c / [c   next / previous hunk
--   <leader>gp  preview hunk diff
--   <leader>gs  stage hunk
--   <leader>gr  reset hunk
--   <leader>gS  stage whole buffer
--   <leader>gR  reset whole buffer
--   <leader>gb  blame current line
--   <leader>gB  toggle full-line blame
--   <leader>gd  diff against index

local gs = require("gitsigns")

gs.setup({
	signs = {
		add = { text = "▎" },
		change = { text = "▎" },
		delete = { text = "" },
		topdelete = { text = "" },
		changedelete = { text = "▎" },
		untracked = { text = "▎" },
	},
	current_line_blame = false,
	current_line_blame_opts = { delay = 300 },
	-- Word-level diff inside changed lines; makes small C edits easy to spot.
	word_diff = true,
})

local function map(mode, lhs, rhs, desc)
	vim.keymap.set(mode, lhs, rhs, { desc = desc, buffer = true })
end

vim.api.nvim_create_autocmd("BufEnter", {
	callback = function()
		if not vim.b.__gitsigns_mapped and gs then
			vim.b.__gitsigns_mapped = true
			map("n", "]c", function()
				gs.nav_hunk("next")
			end, "Next git hunk")
			map("n", "[c", function()
				gs.nav_hunk("prev")
			end, "Previous git hunk")
			map("n", "<leader>gs", gs.stage_hunk, "Stage hunk")
			map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")
			map("n", "<leader>gS", gs.stage_buffer, "Stage buffer")
			map("n", "<leader>gR", gs.reset_buffer, "Reset buffer")
			map("n", "<leader>gp", gs.preview_hunk, "Preview hunk")
			map("n", "<leader>gb", function()
				gs.blame_line({ full = true })
			end, "Blame line")
			map("n", "<leader>gB", gs.toggle_current_line_blame, "Toggle line blame")
			map("n", "<leader>gd", gs.diffthis, "Diff this")
			map("v", "<leader>gs", function()
				gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, "Stage selection")
			map("v", "<leader>gr", function()
				gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, "Reset selection")
		end
	end,
})
