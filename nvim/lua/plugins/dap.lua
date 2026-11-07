-- nvim-dap + codelldb — C / C++ debugging
--
-- codelldb is installed by Mason (package name `codelldb`), which is what lets
-- a single adapter serve both C and C++. clangd/clangd serves LSP; codelldb
-- serves the debugger (it speaks the CodeLLDB DAP protocol and uses LLDB
-- under the hood).
--
-- Keymaps (plugins-setup.lua): <leader>db/dc/dn/di/do/du/dr/dq
--
-- Launching options:
--   1. CMake project  -> cmake-tools.nvim has `DapNew`, or use its run target
--   2. Anything else  -> :DapNew / <leader>dc after setting an executable below
--
-- Adjust the two paths in cpp() if you keep binaries elsewhere.

local dap = require("dap")
local dapui = require("dapui")

-- ---------------------------------------------------------------------------
-- Mason-managed adapter
-- ---------------------------------------------------------------------------
require("mason-nvim-dap").setup({
	ensure_installed = { "codelldb" },
	automatic_installation = true,
	handlers = {},
})

-- mason-nvim-dap registers the `codelldb` adapter automatically. This is the
-- explicit form, kept as documentation of what it does:
--   dap.adapters.codelldb = {
--     type = "server",
--     port = "${port}",
--     executable = {
--       command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
--       args = { "--port", "${port}" },
--     },
--   }

-- ---------------------------------------------------------------------------
-- Debug configurations
-- ---------------------------------------------------------------------------
local function cpp(opts)
	return {
		{
			name = "Launch current file (codelldb)",
			type = "codelldb",
			request = "launch",
			program = function()
				-- Prefer a built binary sitting next to the source, else ask.
				local guess = vim.fn.expand("%:p:r")
				if vim.fn.executable(guess) == 1 then
					return guess
				end
				return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
			end,
			cwd = "${workspaceFolder}",
			stopOnEntry = false,
			args = opts.args or {},
			runInTerminal = false,
			terminal = "integrated",
		},
		{
			name = "Attach to process (codelldb)",
			type = "codelldb",
			request = "attach",
			pid = require("dap.utils").pick_process,
			cwd = "${workspaceFolder}",
		},
	}
end

dap.configurations.c = cpp({})
dap.configurations.cpp = cpp({})
dap.configurations.rust = cpp({})

-- Always set the C/C++ adapter to codelldb. clangd is a *language server* and
-- cannot debug; some setups wrongly point the adapter at it.
dap.adapters.c = dap.adapters.codelldb
dap.adapters.cpp = dap.adapters.codelldb

-- ---------------------------------------------------------------------------
-- UI
-- ---------------------------------------------------------------------------
dapui.setup({
	icons = { expanded = "", collapsed = "", current_frame = "" },
	layouts = {
		{
			elements = {
				{ id = "scopes", size = 0.35 },
				{ id = "breakpoints", size = 0.2 },
				{ id = "stacks", size = 0.25 },
				{ id = "watches", size = 0.2 },
			},
			size = 40,
			position = "left",
		},
		{
			elements = {
				{ id = "repl", size = 0.5 },
				{ id = "console", size = 0.5 },
			},
			size = 0.3,
			position = "bottom",
		},
	},
})

require("nvim-dap-virtual-text").setup({ commented = true })

dap.listeners.after.event_initialized["dapui_config"] = function()
	dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
	dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
	dapui.close()
end
