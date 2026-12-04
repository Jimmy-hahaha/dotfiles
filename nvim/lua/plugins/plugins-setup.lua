local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	{ "catppuccin/nvim", name = "catppuccin", priority = 1000 },
    {
        "saghen/blink.cmp",
        dependencies = { "rafamadriz/friendly-snippets" },

        version = "*",

        opts = {
            keymap = {
                preset = "enter",
                ["<Up>"] = { "select_prev", "fallback" },
                ["<Down>"] = { "select_next", "fallback" },
                ["<Tab>"] = { "select_next", "fallback" },
                ["<S-Tab>"] = { "select_prev", "fallback" },
                ["<C-b>"] = { "scroll_documentation_up", "fallback" },
                ["<C-f>"] = { "scroll_documentation_down", "fallback" },
                ["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
            },

            appearance = {
                nerd_font_variant = "mono",
            },

            sources = {
                default = { "lsp", "path", "snippets", "buffer" },

            },

            fuzzy = { implementation = "prefer_rust_with_warning" },
            completion = {
                keyword = { range = "prefix" },
                menu = {
                    draw = {
                        treesitter = { "lsp" },
                    },
                },
                trigger = { show_on_trigger_character = true },
                documentation = {
                    auto_show = true,
                },
            },

            signature = { enabled = true },
        },
        opts_extend = { "sources.default" },
    },

    {
        "mason-org/mason.nvim",
        cmd = { "Mason", "MasonInstall", "MasonUninstall" },
    },
    {
        "mason-org/mason-lspconfig.nvim",
        dependencies = {
            "mason-org/mason.nvim",
            "neovim/nvim-lspconfig",
        },
        lazy = false,
    },
    { "neovim/nvim-lspconfig" },
    {
        "stevearc/conform.nvim",
        cmd = "ConformInfo",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("plugins.conform")
        end,
    },

    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "MunifTanjim/nui.nvim",
            "nvim-tree/nvim-web-devicons",
        },
        lazy = false,
        cmd = "Neotree",
        config = function()
            require("plugins.neo-tree")
        end,
    },

    {
        "akinsho/bufferline.nvim",
        version = "*",
        dependencies = "nvim-tree/nvim-web-devicons",
        event = "VeryLazy",
        config = function()
            require("plugins.bufferline")
        end,
    },

    {
        "akinsho/toggleterm.nvim",
        version = "*",
        config = function()
            require("plugins.toggleterm")
        end,
    },

    {
        "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        cmd = "Telescope",
        keys = {
            { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
            { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live grep" },
            { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
            { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help tags" },
            { "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Recent files" },
            { "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Buffer symbols" },
            { "<leader>fS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", desc = "Workspace symbols" },
            { "<leader>fd", "<cmd>Telescope diagnostics<cr>", desc = "Diagnostics" },
            { "<leader>fw", "<cmd>Telescope grep_string<cr>", desc = "Word under cursor" },
            { "<leader>fk", "<cmd>Telescope keymaps<cr>", desc = "Keymaps" },
            { "<leader>fc", "<cmd>Telescope commands<cr>", desc = "Commands" },
            { "<leader>gc", "<cmd>Telescope git_commits<cr>", desc = "Git commits" },
            { "<leader>gb", "<cmd>Telescope git_branches<cr>", desc = "Git branches" },
            { "<leader>gd", "<cmd>Telescope git_status<cr>", desc = "Git status" },
            { "<leader>fp", "<cmd>Telescope projects<cr>", desc = "Projects" },
            { "<leader>fo", "<cmd>Telescope aerial<cr>", desc = "Symbol outline picker" },
            { "<leader>py", "<cmd>Telescope yank_history<cr>", desc = "Yank history" },
        },
        config = function()
            require("plugins.telescope")
        end,
    },
    {
        "nvim-telescope/telescope-fzf-native.nvim",
        dependencies = { "nvim-telescope/telescope.nvim" },
        cmd = "Telescope",
    },

    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            require("plugins.treesitter")
        end,
    },

    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("plugins.gitsigns")
        end,
    },

    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            preset = "helix",
            spec = {
                { "<leader>f", group = "find" },
                { "<leader>b", group = "build" },
                { "<leader>d", group = "debug" },
                { "<leader>g", group = "git" },
                { "<leader>t", group = "terminal / toggle" },
                { "<leader>x", group = "diagnostics / TODO" },
                { "<leader>a", group = "run / tasks" },
                { "<leader>c", group = "code / conflicts" },
                { "<leader>p", group = "yank" },
            },
        },
    },

    {
        "uga-rosa/ccc.nvim",
        event = "VeryLazy",
        opts = {
            highlighter = {
                auto_enable = true,
                lsp = true,
            },
        },
    },

    {
        "numToStr/Comment.nvim",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("plugins.editing").comment()
        end,
    },

    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {
            check_ts = true,
        },
    },

    {
        "kylechui/nvim-surround",
        version = "*",
        event = "VeryLazy",
        opts = {},
    },

    {
        "stevearc/overseer.nvim",
        cmd = { "OverseerRun", "OverseerToggle", "OverseerOpen" },
        keys = {
            { "<leader>at", "<cmd>OverseerToggle<cr>", desc = "Task list" },
            { "<leader>ar", "<cmd>OverseerRun<cr>", desc = "Run task" },
            { "<leader>aq", "<cmd>OverseerQuickAction<cr>", desc = "Task quick action" },
        },
        config = function()
            require("plugins.overseer")
        end,
    },

    {
        "mfussenegger/nvim-dap",
        dependencies = {
            { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
            "theHamsta/nvim-dap-virtual-text",
            { "jay-babu/mason-nvim-dap.nvim", dependencies = { "mason-org/mason.nvim" } },
        },
        keys = {
            { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
            { "<leader>dc", function() require("dap").continue() end, desc = "Continue / start" },
            { "<leader>dn", function() require("dap").step_over() end, desc = "Step over" },
            { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
            { "<leader>do", function() require("dap").step_out() end, desc = "Step out" },
            { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle debug UI" },
            { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
            { "<leader>dq", function() require("dap").terminate() end, desc = "Terminate" },
        },
        config = function()
            require("plugins.dap")
        end,
    },

    {
        "Civitasv/cmake-tools.nvim",
        ft = "cmake",
        cmd = { "CMakeGenerate", "CMakeBuild", "CMakeRun", "CMakeSelectBuildType" },
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            require("plugins.cmake")
        end,
    },

    {
        "stevearc/aerial.nvim",
        cmd = "AerialToggle",
        keys = {
            { "<leader>o", "<cmd>AerialToggle!<cr>", desc = "Symbol outline" },
            { "<leader>fo", "<cmd>Telescope aerial<cr>", desc = "Symbols (picker)" },
        },
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
        },
        config = function()
            require("plugins.aerial")
        end,
    },

    {
        "ahmedkhalf/project.nvim",
        event = "VeryLazy",
        config = function()
            require("plugins.qol").project()
        end,
    },
    {
        "folke/todo-comments.nvim",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = { "nvim-lua/plenary.nvim" },
        keys = {
            { "]t", function() require("todo-comments").jump_next() end, desc = "Next TODO" },
            { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous TODO" },
            { "<leader>xt", "<cmd>TodoTelescope<cr>", desc = "TODO list" },
            { "<leader>xT", "<cmd>TodoTelescope keywords=TODO,FIX,FIXME,BUG<cr>", desc = "TODO + FIXME" },
        },
        config = function()
            require("plugins.qol").todo()
        end,
    },
    {
        "akinsho/git-conflict.nvim",
        version = "*",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("plugins.qol").conflict()
        end,
    },
    {
        "gbprod/yanky.nvim",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = { "nvim-telescope/telescope.nvim" },
        config = function()
            require("plugins.qol").yanky()
        end,
    },

    {
        "igorlfs/nvim-dap-view",
        dependencies = { "mfussenegger/nvim-dap" },
        cmd = { "DapViewOpen", "DapViewClose", "DapViewToggle" },
        keys = {
            { "<leader>dv", "<cmd>DapViewToggle<cr>", desc = "Toggle debug view" },
            { "<leader>dw", function() require("dap-view").add_expr() end, desc = "Add watch" },
        },
        config = function()
            require("plugins.dap-view")
        end,
    },

    {
        "folke/flash.nvim",
        event = "VeryLazy",
        config = function()
            require("plugins.nav")
        end,
    },
    {
        "HiPhish/rainbow-delimiters.nvim",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        event = "VeryLazy",
    },
    {
        "Wansmer/treesj",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        keys = {
            { "<leader>cj", function() require("treesj").toggle() end, desc = "Split/join block" },
            { "<leader>cs", function() require("treesj").split() end, desc = "Split block" },
            { "<leader>cm", function() require("treesj").join() end, desc = "Join block" },
        },
    },

    {
        "nvim-telescope/telescope-ui-select.nvim",
        dependencies = { "nvim-telescope/telescope.nvim" },
        event = "VeryLazy",
        config = function()
            require("plugins.ui-select")
        end,
    },

    {
        "ThePrimeagen/git-worktree.nvim",
        dependencies = { "nvim-telescope/telescope.nvim", "nvim-lua/plenary.nvim" },
        cmd = { "GitWorktree" },
        keys = {
            { "<leader>gw", "<cmd>lua require('telescope').extensions.git_worktree.git_worktrees()<cr>", desc = "Worktrees" },
            { "<leader>gn", "<cmd>lua require('telescope').extensions.git_worktree.create_git_worktree()<cr>", desc = "New worktree" },
        },
        config = function()
            require("plugins.worktree")
        end,
    },

    { import = "plugins.extras" },

    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        event = "VeryLazy",
        config = function()
            require("plugins.appearance")
        end,
    },
    {
        "lukas-reineke/indent-blankline.nvim",
        main = "ibl",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = { "nvim-treesitter/nvim-treesitter" },
    },
})

require("plugins.lsp")

