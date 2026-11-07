local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	-- colorscheme manager
	{ "catppuccin/nvim", name = "catppuccin", priority = 1000 },
    {
        "saghen/blink.cmp",
        -- optional: provides snippets for the snippet source
        dependencies = { "rafamadriz/friendly-snippets" },

        -- use a release tag to download pre-built binaries
        version = "*",
        -- AND/OR build from source, requires nightly: https://rust-lang.github.io/rustup/concepts/channels.html#working-with-nightly-rust
        -- build = 'cargo build --release',
        -- If you use nix, you can build from source using latest nightly rust with:
        -- build = 'nix run .#build-plugin',

        opts = {
            -- 'default' (recommended) for mappings similar to built-in completions (C-y to accept)
            -- 'super-tab' for mappings similar to vscode (tab to accept)
            -- 'enter' for enter to accept
            -- 'none' for no mappings
            --
            -- All presets have the following mappings:
            -- C-space: Open menu or open docs if already open
            -- C-n/C-p or Up/Down: Select next/previous item
            -- C-e: Hide menu
            -- C-k: Toggle signature help (if signature.enabled = true)
            --
            -- See :h blink-cmp-config-keymap for defining your own keymap
            keymap = {
                -- Each keymap may be a list of commands and/or functions
                preset = "enter",
                -- Select completions
                ["<Up>"] = { "select_prev", "fallback" },
                ["<Down>"] = { "select_next", "fallback" },
                ["<Tab>"] = { "select_next", "fallback" },
                ["<S-Tab>"] = { "select_prev", "fallback" },
                -- Scroll documentation
                ["<C-b>"] = { "scroll_documentation_up", "fallback" },
                ["<C-f>"] = { "scroll_documentation_down", "fallback" },
                -- Show/hide signature
                ["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
            },

            appearance = {
                -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
                -- Adjusts spacing to ensure icons are aligned
                nerd_font_variant = "mono",
            },

            sources = {
                -- `lsp`, `buffer`, `snippets`, `path` and `omni` are built-in
                -- so you don't need to define them in `sources.providers`
                default = { "lsp", "path", "snippets", "buffer" },

                -- Sources are configured via the sources.providers table
            },

            -- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
            -- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
            -- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
            --
            -- See the fuzzy documentation for more information
            fuzzy = { implementation = "prefer_rust_with_warning" },
            completion = {
                -- The keyword should only matchh against the text before
                keyword = { range = "prefix" },
                menu = {
                    -- Use treesitter to highlight the label text for the given list of sources
                    draw = {
                        treesitter = { "lsp" },
                    },
                },
                -- Show completions after tying a trigger character, defined by the source
                trigger = { show_on_trigger_character = true },
                documentation = {
                    -- Show documentation automatically
                    auto_show = true,
                },
            },

            -- Signature help when tying
            signature = { enabled = true },
        },
        opts_extend = { "sources.default" },
    },

    -- ------------------------------------------------------------------
    -- LSP
    -- ------------------------------------------------------------------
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
        -- Loads eagerly so that `ensure_installed` in lua/plugins/lsp.lua runs
        -- at startup and downloads the configured language servers.
        lazy = false,
    },
    { "neovim/nvim-lspconfig" },
    -- Formatting -> lua/plugins/conform.lua (formatters + format-on-save)
    {
        "stevearc/conform.nvim",
        cmd = "ConformInfo",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("plugins.conform")
        end,
    },

    -- ------------------------------------------------------------------
    -- File explorer  ->  lua/plugins/neo-tree.lua
    -- ------------------------------------------------------------------
    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "MunifTanjim/nui.nvim",
            "nvim-tree/nvim-web-devicons", -- optional, but recommended
        },
        lazy = false,
        cmd = "Neotree",
        config = function()
            require("plugins.neo-tree")
        end,
    },

    -- ------------------------------------------------------------------
    -- Bufferline  ->  lua/plugins/bufferline.lua
    -- ------------------------------------------------------------------
    {
        "akinsho/bufferline.nvim",
        version = "*",
        dependencies = "nvim-tree/nvim-web-devicons",
        event = "VeryLazy",
        config = function()
            require("plugins.bufferline")
        end,
    },

    -- ------------------------------------------------------------------
    -- Terminal  ->  lua/plugins/toggleterm.lua
    -- ------------------------------------------------------------------
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        config = function()
            require("plugins.toggleterm")
        end,
    },

    -- ------------------------------------------------------------------
    -- Fuzzy finder  ->  lua/plugins/telescope.lua
    -- ------------------------------------------------------------------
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
            -- The rest of the pickers are bound in lua/plugins/telescope.lua,
            -- which runs as telescope's config once a key fires.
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
    -- The old `nvim-telescope/telescope-fzf.nvim` repo was deleted; this is
    -- its maintained successor. Requires the `fzf` binary on $PATH.
    {
        "nvim-telescope/telescope-fzf-native.nvim",
        dependencies = { "nvim-telescope/telescope.nvim" },
        cmd = "Telescope",
    },

    -- ------------------------------------------------------------------
    -- Treesitter  ->  lua/plugins/treesitter.lua
    --
    -- `main` is a full rewrite targeting Nvim 0.12 (this machine has 0.12.6).
    -- The old `master` branch is frozen and only kept for Nvim 0.11.
    -- Treesitter is NOT lazily loadable.
    -- Build requires `tree-sitter-cli` on $PATH: pacman -S tree-sitter-cli
    -- ------------------------------------------------------------------
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            require("plugins.treesitter")
        end,
    },

    -- ------------------------------------------------------------------
    -- Git hunks in the sign column  ->  lua/plugins/gitsigns.lua
    -- ------------------------------------------------------------------
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("plugins.gitsigns")
        end,
    },

    -- ------------------------------------------------------------------
    -- <leader> hint popup (SPC is already the leader)
    -- ------------------------------------------------------------------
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

    -- ------------------------------------------------------------------
    -- Color preview (#RRGGBB, rgb(), hsl()) — useful with toggled bg colors
    -- ------------------------------------------------------------------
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

    -- ------------------------------------------------------------------
    -- Comments (gc / gcc)  ->  lua/plugins/editing.lua
    -- ------------------------------------------------------------------
    {
        "numToStr/Comment.nvim",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("plugins.editing").comment()
        end,
    },

    -- Auto-close brackets / quotes
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {
            check_ts = true, -- use treesitter to avoid pairing inside strings/comments
        },
    },

    -- Surround: sa / sd / sr, and gsa in normal mode
    {
        "kylechui/nvim-surround",
        version = "*",
        event = "VeryLazy",
        opts = {},
    },

    -- ------------------------------------------------------------------
    -- Task runner (build / run / test)  ->  lua/plugins/overseer.lua
    -- ------------------------------------------------------------------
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

    -- ------------------------------------------------------------------
    -- Debugger (DAP)  ->  lua/plugins/dap.lua
    -- codelldb is installed through Mason; it debugs C, C++ (and Rust).
    -- ------------------------------------------------------------------
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
            "theHamsta/nvim-dap-virtual-text",
            -- `mason-nvim-dap` is what makes Mason know about `codelldb`.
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

    -- ------------------------------------------------------------------
    -- CMake integration  ->  lua/plugins/cmake.lua
    -- ------------------------------------------------------------------
    {
        "Civitasv/cmake-tools.nvim",
        ft = "cmake",
        cmd = { "CMakeGenerate", "CMakeBuild", "CMakeRun", "CMakeSelectBuildType" },
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            require("plugins.cmake")
        end,
    },

    -- ------------------------------------------------------------------
    -- Symbol outline  ->  lua/plugins/aerial.lua
    -- ------------------------------------------------------------------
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

    -- ------------------------------------------------------------------
    -- Small QoL plugins  ->  lua/plugins/qol.lua
    -- The `keys`/`config` live in that file; specs here stay minimal.
    -- ------------------------------------------------------------------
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

    -- ------------------------------------------------------------------
    -- Debug UI  ->  lua/plugins/dap-view.lua
    -- ------------------------------------------------------------------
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

    -- ------------------------------------------------------------------
    -- Navigation / reading  ->  lua/plugins/nav.lua
    -- ------------------------------------------------------------------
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

    -- ------------------------------------------------------------------
    -- Telescope ui-select  ->  lua/plugins/ui-select.lua
    -- ------------------------------------------------------------------
    {
        "nvim-telescope/telescope-ui-select.nvim",
        dependencies = { "nvim-telescope/telescope.nvim" },
        event = "VeryLazy",
        config = function()
            require("plugins.ui-select")
        end,
    },

    -- ------------------------------------------------------------------
    -- Git worktrees  ->  lua/plugins/worktree.lua
    -- ------------------------------------------------------------------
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

    -- ------------------------------------------------------------------
    -- C/C++ extras  ->  lua/plugins/extras.lua
    -- grug-far (project search & replace) + source/header switch keymap.
    -- ------------------------------------------------------------------
    { import = "plugins.extras" },

    -- ------------------------------------------------------------------
    -- Look and feel  ->  lua/plugins/appearance.lua
    -- ------------------------------------------------------------------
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

-- LSP setup lives here so that `ensure_installed` runs once mason-lspconfig
-- is loaded (see the spec above).
require("plugins.lsp")

