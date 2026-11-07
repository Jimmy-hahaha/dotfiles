-- Order matters: `vim.g.mapleader` / `maplocalleader` must be set BEFORE
-- lazy.nvim is loaded, otherwise every `<leader>` mapping registered in a
-- plugin spec's `keys` gets the wrong prefix. core/keymaps only *uses* the
-- leader, so keep it after the leader is set but the plugin specs can come
-- after, once the prefix is final.
require("core.leader")
require("core.options")
require("core.keymaps")
require("plugins.plugins-setup")
require("plugins.colorscheme")
