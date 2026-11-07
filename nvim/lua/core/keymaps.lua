-- define common options
local opts = {
    noremap = true,      -- non-recursive
    silent = true,       -- do not show message
}
-- set primary key (already set in core/leader.lua, which init.lua loads
-- before this file; kept here as a safety net for anyone sourcing keymaps
-- directly from a -u override)
if vim.g.mapleader == nil then
    vim.g.mapleader = " "
end

-----------------
-- Normal mode --
-----------------

-- Hint: see `:h vim.map.set()`
-- Better window navigation
vim.keymap.set('n', '<C-h>', '<C-w>h', opts)
vim.keymap.set('n', '<C-j>', '<C-w>j', opts)
vim.keymap.set('n', '<C-k>', '<C-w>k', opts)
vim.keymap.set('n', '<C-l>', '<C-w>l', opts)

-- Resize with arrows
-- delta: 2 lines
vim.keymap.set('n', '<C-Up>', ':resize -2<CR>', opts)
vim.keymap.set('n', '<C-Down>', ':resize +2<CR>', opts)
vim.keymap.set('n', '<C-Left>', ':vertical resize -2<CR>', opts)
vim.keymap.set('n', '<C-Right>', ':vertical resize +2<CR>', opts)

-- delete into blackhole register
-- Note: do NOT map bare 'd' -- it breaks the operator (dw, diw, dap, ...)
vim.keymap.set('n', 'D', '"_D', opts)
vim.keymap.set('n', 'dd', '"_dd', opts)

-- file tab
vim.keymap.set('n', 'L', '<Cmd>bn<CR>', opts)
vim.keymap.set('n', 'H', '<Cmd>bp<CR>', opts)

-- neo-tree
vim.keymap.set('n', '<leader>e', '<Cmd>Neotree reveal<CR>', opts)

-- close buffer
vim.keymap.set('n', 't', '<Cmd>bd<CR>', opts)

-----------------
-- Visual mode --
-----------------

-- Hint: start visual mode with the same area as the previous area and the same mode
vim.keymap.set('v', '<', '<gv', opts)
vim.keymap.set('v', '>', '>gv', opts)

-----------------
-- Insert mode --
-----------------

vim.keymap.set('i', 'jk', '<ESC>', opts)


-----------------
-- Terminal mode --
-----------------
-- ToggleTerm
vim.keymap.set("t", "jk", "<C-\\><C-n>", {noremap = true, silent = true})
vim.keymap.set("t", "<C-l>", "<Cmd> wincmd l<CR>", {noremap = true, silent = true})
vim.keymap.set("t", "<C-h>", "<Cmd> wincmd h<CR>", {noremap = true, silent = true})
vim.keymap.set("t", "<C-j>", "<Cmd> wincmd j<CR>", {noremap = true, silent = true})
vim.keymap.set("t", "<C-k>", "<Cmd> wincmd k<CR>", {noremap = true, silent = true})

