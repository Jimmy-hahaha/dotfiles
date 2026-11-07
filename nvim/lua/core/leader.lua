-- Leader keys. Split out of core.keymaps.lua because lazy.nvim refuses to
-- start if `vim.g.mapleader` is still unset when it loads, and the specs in
-- plugins-setup.lua register `<leader>` mappings at definition time -- so the
-- leader has to be in place before that file is required.
vim.g.mapleader = " "
vim.g.maplocalleader = " "
