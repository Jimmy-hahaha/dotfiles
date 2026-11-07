-- LSP configuration
-- Note: Neovim 0.11+ uses the native vim.lsp.config API.
-- The blog's `lspconfig.<name>.setup()` API was removed in 0.12, so we use
-- `vim.lsp.config` + `vim.lsp.enable` instead.
--
-- Order matters: mason -> mason-lspconfig -> vim.lsp.config

require("mason").setup({
	ui = {
		icons = {
			package_installed = "✓",
			package_pending = "➜",
			package_uninstalled = "✗",
		},
	},
})

require("mason-lspconfig").setup({
	-- Lua language server.
	-- `ensure_installed` takes nvim-lspconfig SERVER names, not Mason package
	-- names. Mason's package is `lua-language-server`, but the server name is
	-- `lua_ls`. Full list:
	-- https://nvim-neorocks.github.io/nvim-lspconfig/#server-configurations
	ensure_installed = { "lua_ls" },

	-- clangd is deliberately NOT listed here: your system already ships
	-- clangd 23.1.1 at /usr/sbin/clangd, and Neovim picks it up from $PATH.
	-- Letting Mason download its own copy would re-download ~100MB on every
	-- start. If you ever want the Mason-managed version instead, run
	-- `:MasonInstall clangd` and add "clangd" back to the list above.
})

local opts = { noremap = true, silent = true }

-- Global diagnostic keymaps
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, opts)
vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)

-- Formatting lives in lua/plugins/conform.lua (setup + <leader>cf keymap),
-- so there is nothing to bind here.

-- Only map the buffer-local keys once a server has attached.
local on_attach = function(client, bufnr)
	local bufopts = { noremap = true, silent = true, buffer = bufnr }
	vim.keymap.set("n", "gD", vim.lsp.buf.declaration, bufopts)
	vim.keymap.set("n", "gd", vim.lsp.buf.definition, bufopts)
	vim.keymap.set("n", "K", vim.lsp.buf.hover, bufopts)
	vim.keymap.set("n", "gi", vim.lsp.buf.implementation, bufopts)
	vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, bufopts)
	vim.keymap.set("n", "<leader>D", vim.lsp.buf.type_definition, bufopts)
	vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, bufopts)
	vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, bufopts)
	vim.keymap.set("n", "gr", vim.lsp.buf.references, bufopts)
	vim.keymap.set("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, bufopts)
	vim.keymap.set("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, bufopts)
	vim.keymap.set("n", "<leader>wl", function()
		print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
	end, bufopts)

	-- Enable completion triggered by <C-x><C-o>
	vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"

	-- clangd / C++ inlay hints (requires Neovim 0.10+)
	if client.name == "clangd" then
		vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
	end
end

-- LSP capabilities merged from every configured server. blink.cmp ships a
-- ready-made one; fall back to the defaults if the module isn't there yet.
local capabilities = vim.lsp.protocol.make_client_capabilities()
local blink_ok, blink = pcall(require, "blink.cmp")
if blink_ok and blink.get_lsp_capabilities then
	capabilities = blink.get_lsp_capabilities(capabilities)
end

-- Server configs
vim.lsp.config("clangd", {
	on_attach = on_attach,
	capabilities = capabilities,
	cmd = {
		"clangd",
		"--background-index",
		"--clang-tidy",
		"--header-insertion=never", -- don't auto-add #include
		"--completion-style=detailed",
		"--function-arg-placeholders=0", -- no (arg, arg) filler in completions
		"-j=4",
	},
})

-- ---------------------------------------------------------------------------
-- Clangd diagnostics staging
--
-- C/C++ with heavy macros or partial headers produces a wall of false
-- positives ("use of undeclared identifier" on generated code). Staging lets
-- you mute them without turning clangd off entirely:
--
--   <leader>xh  show all diagnostics
--   <leader>xm  mute ALL diagnostics
--   <leader>xe  errors only
--   <leader>xw  errors + warnings
--
-- These set vim.diagnostic filters for the current session only; clangd keeps
-- analyzing, so hover / completion / goto still work.
-- ---------------------------------------------------------------------------
local function set_diag_severity(severities)
	vim.diagnostic.config({
		severity_sort = true,
		severity = severities,
	})
	local n = #severities
	vim.notify("diagnostics: " .. (n == 0 and "muted" or (n .. " severity level(s) shown")))
end

local SEVERITY = vim.diagnostic.severity
vim.keymap.set("n", "<leader>xh", function()
	set_diag_severity({ SEVERITY.ERROR, SEVERITY.WARN, SEVERITY.INFO, SEVERITY.HINT })
end, { desc = "Diagnostics: show all" })
vim.keymap.set("n", "<leader>xe", function()
	set_diag_severity({ SEVERITY.ERROR })
end, { desc = "Diagnostics: errors only" })
vim.keymap.set("n", "<leader>xw", function()
	set_diag_severity({ SEVERITY.ERROR, SEVERITY.WARN })
end, { desc = "Diagnostics: errors + warnings" })
vim.keymap.set("n", "<leader>xm", function()
	set_diag_severity({})
end, { desc = "Diagnostics: mute all" })

vim.lsp.config("lua_ls", {
	on_attach = on_attach,
	settings = {
		Lua = {
			runtime = {
				-- Tell the language server which version of Lua you're using.
				version = "LuaJIT",
			},
			diagnostics = {
				globals = { "vim" },
			},
			workspace = {
				-- Make the server aware of Neovim runtime files.
				library = vim.api.nvim_get_runtime_file("", true),
			},
			telemetry = {
				enable = false,
			},
		},
	},
})

-- Enable the servers we configured above.
vim.lsp.enable("clangd")
vim.lsp.enable("lua_ls")

-- ---------------------------------------------------------------------------
-- .h files: C or C++?
--
-- clangd picks its language from the extension, so a plain `foo.h` is treated
-- as C. In a C++ project that means std:: headers light up red. Heuristic:
-- prefer the project's build files, fall back to sniffing the file header.
-- Override per buffer with `:setfiletype cpp` (or `c`) when the guess is wrong.
-- ---------------------------------------------------------------------------
local function detect_header_lang(path)
	local dir = vim.fs.dirname(path)
	local name = vim.fs.basename(path)
	local is_cpp = false

	-- 1. compile_commands.json / .clangd in this or any parent directory.
	local root = vim.fs.root(dir, { "compile_commands.json", ".clangd", "CMakeLists.txt", ".git" })
	if root then
		if vim.fn.filereadable(root .. "/.clangd") == 1 then
			local ok, lines = pcall(vim.fn.readfile, root .. "/.clangd")
			if ok and table.concat(lines, "\n"):find("%-xc%+%+") then
				is_cpp = true
			end
		end
		if not is_cpp and vim.fn.filereadable(root .. "/compile_commands.json") == 1 then
			local ok, raw = pcall(vim.fn.readfile, root .. "/compile_commands.json")
			if ok then
				local text = table.concat(raw, "\n")
				-- Any C++ source file in the compile DB is a strong signal.
				if text:find("%.cpp") or text:find("%.cc") or text:find("%.cxx") then
					is_cpp = true
				end
			end
		end
		is_cpp = is_cpp or vim.fn.filereadable(root .. "/CMakeLists.txt") == 1
	end

	-- 2. Sniff the first lines of the header itself.
	if not is_cpp then
		local ok, lines = pcall(vim.fn.readfile, path, "", 40)
		if ok then
			for _, line in ipairs(lines) do
				if
					line:match("^%s*#%s*include%s*<[%w_:]+>") -- <vector>, <string>, ...
					or line:match("namespace%s+%w+")
					or line:match("class%s+%w+")
					or line:match("template%s*<")
					or line:match("extern%s+\"C%+%+\"")
				then
					is_cpp = true
					break
				end
			end
		end
	end

	-- 3. A sibling .cpp / .cc with the same stem.
	if not is_cpp and name:match("%.h$") then
		local stem = name:gsub("%.h$", "")
		for _, ext in ipairs({ ".cpp", ".cc", ".cxx" }) do
			if vim.fn.filereadable(dir .. "/" .. stem .. ext) == 1 then
				is_cpp = true
				break
			end
		end
	end

	return is_cpp and "cpp" or "c"
end

vim.api.nvim_create_autocmd("BufReadPre", {
	pattern = "*.h",
	callback = function(args)
		-- Respect an explicit modeline / user override.
		if vim.g.force_header_lang then
			return
		end
		local path = vim.api.nvim_buf_get_name(args.buf)
		if path == "" then
			return
		end
		vim.b[args.buf].header_lang = detect_header_lang(path)
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function(args)
		local lang = vim.b[args.buf].header_lang
		if not lang then
			return
		end
		if vim.api.nvim_buf_get_name(args.buf):match("%.h$") and vim.bo[args.buf].filetype ~= lang then
			vim.bo[args.buf].filetype = lang
		end
	end,
})
