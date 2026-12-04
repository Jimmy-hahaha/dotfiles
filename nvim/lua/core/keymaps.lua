local opts = {
    noremap = true,
    silent = true,
}
if vim.g.mapleader == nil then
    vim.g.mapleader = " "
end

vim.keymap.set('n', '<C-h>', '<C-w>h', opts)
vim.keymap.set('n', '<C-j>', '<C-w>j', opts)
vim.keymap.set('n', '<C-k>', '<C-w>k', opts)
vim.keymap.set('n', '<C-l>', '<C-w>l', opts)

vim.keymap.set('n', '<C-Up>', ':resize -2<CR>', opts)
vim.keymap.set('n', '<C-Down>', ':resize +2<CR>', opts)
vim.keymap.set('n', '<C-Left>', ':vertical resize -2<CR>', opts)
vim.keymap.set('n', '<C-Right>', ':vertical resize +2<CR>', opts)

vim.keymap.set('n', 'D', '"_D', opts)
vim.keymap.set('n', 'dd', '"_dd', opts)

vim.keymap.set('n', 'L', '<Cmd>bn<CR>', opts)
vim.keymap.set('n', 'H', '<Cmd>bp<CR>', opts)

vim.keymap.set('n', '<leader>e', '<Cmd>Neotree reveal<CR>', opts)

vim.keymap.set('n', 't', '<Cmd>bd<CR>', opts)

vim.keymap.set('v', '<', '<gv', opts)
vim.keymap.set('v', '>', '>gv', opts)

vim.keymap.set('i', 'jk', '<ESC>', opts)

vim.keymap.set("t", "jk", "<C-\\><C-n>", {noremap = true, silent = true})
vim.keymap.set("t", "<C-l>", "<Cmd> wincmd l<CR>", {noremap = true, silent = true})
vim.keymap.set("t", "<C-h>", "<Cmd> wincmd h<CR>", {noremap = true, silent = true})
vim.keymap.set("t", "<C-j>", "<Cmd> wincmd j<CR>", {noremap = true, silent = true})
vim.keymap.set("t", "<C-k>", "<Cmd> wincmd k<CR>", {noremap = true, silent = true})

