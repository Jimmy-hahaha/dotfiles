local dap = require("dap")
local dapui = require("dapui")

require("mason-nvim-dap").setup({
	ensure_installed = { "codelldb" },
	automatic_installation = true,
	handlers = {},
})

local function cpp(opts)
	return {
		{
			name = "Launch current file (codelldb)",
			type = "codelldb",
			request = "launch",
			program = function()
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

dap.adapters.c = dap.adapters.codelldb
dap.adapters.cpp = dap.adapters.codelldb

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

