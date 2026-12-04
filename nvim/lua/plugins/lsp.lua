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
	ensure_installed = { "lua_ls" },

})

local opts = { noremap = true, silent = true }

vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, opts)
vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)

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

	vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"

	if client.name == "clangd" then
		vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
	end
end

local capabilities = vim.lsp.protocol.make_client_capabilities()
local blink_ok, blink = pcall(require, "blink.cmp")
if blink_ok and blink.get_lsp_capabilities then
	capabilities = blink.get_lsp_capabilities(capabilities)
end

vim.lsp.config("clangd", {
	on_attach = on_attach,
	capabilities = capabilities,
	cmd = {
		"clangd",
		"--background-index",
		"--clang-tidy",
		"--header-insertion=never",
		"--completion-style=detailed",
		"--function-arg-placeholders=0",
		"-j=4",
	},
})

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
				version = "LuaJIT",
			},
			diagnostics = {
				globals = { "vim" },
			},
			workspace = {
				library = vim.api.nvim_get_runtime_file("", true),
			},
			telemetry = {
				enable = false,
			},
		},
	},
})

vim.lsp.enable("clangd")
vim.lsp.enable("lua_ls")

local function detect_header_lang(path)
	local dir = vim.fs.dirname(path)
	local name = vim.fs.basename(path)
	local is_cpp = false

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
				if text:find("%.cpp") or text:find("%.cc") or text:find("%.cxx") then
					is_cpp = true
				end
			end
		end
		is_cpp = is_cpp or vim.fn.filereadable(root .. "/CMakeLists.txt") == 1
	end

	if not is_cpp then
		local ok, lines = pcall(vim.fn.readfile, path, "", 40)
		if ok then
			for _, line in ipairs(lines) do
				if
					line:match("^%s*#%s*include%s*<[%w_:]+>")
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

