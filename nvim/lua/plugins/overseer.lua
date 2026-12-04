require("overseer").setup({
	templates = { "builtin" },
	task_list = {
		bindings = {
			["<C-l>"] = false,
			["<C-h>"] = false,
		},
	},
	component_aliases = {
		default = {
			"on_exit_set_status",
			{ "on_output_quickfix", open = false, set_diagnostics = true },
			"on_complete_notify",
			"on_complete_dispose",
		},
	},
})

local function current_file()
	local f = vim.api.nvim_buf_get_name(0)
	if f == "" then
		vim.notify("Buffer has no file name", vim.log.levels.WARN)
		return nil
	end
	return f
end

local function out_path(ext)
	return vim.fn.expand("%:p:r") .. ext
end

require("overseer").register_template({
	name = "C: build current file",
	builder = function()
		local src = current_file()
		if not src then
			return {}
		end
		return {
			cmd = { "gcc", "-g", "-O0", "-Wall", "-Wextra", "-std=c17", src, "-o", out_path(""), "-lm" },
			components = {
				{ "on_output_quickfix", open_on_error = true },
				"default",
			},
		}
	end,
})

require("overseer").register_template({
	name = "C++: build current file",
	builder = function()
		local src = current_file()
		if not src then
			return {}
		end
		return {
			cmd = {
				"g++",
				"-g",
				"-O0",
				"-Wall",
				"-Wextra",
				"-std=c++20",
				src,
				"-o",
				out_path(""),
			},
			components = {
				{ "on_output_quickfix", open_on_error = true },
				"default",
			},
		}
	end,
})

require("overseer").register_template({
	name = "C/C++: run current file",
	builder = function()
		local src = current_file()
		if not src then
			return {}
		end
		local bin = out_path("")
		if vim.fn.executable(bin) == 0 then
			return {
				cmd = { "sh", "-c", "echo 'not built yet: " .. bin .. "'" },
				components = { "default" },
			}
		end
		return { cmd = { bin }, components = { "default" } }
	end,
})

local extra_cflags = {}

vim.keymap.set("n", "<leader>bf", function()
	local input = vim.fn.input("Extra -D flags (e.g. DEBUG=1 LOG=3): ")
	if input == "" then
		extra_cflags = {}
		vim.notify("Extra C flags cleared")
		return
	end
	extra_cflags = {}
	for def in input:gmatch("[^%s]+") do
		extra_cflags[#extra_cflags + 1] = "-D" .. def
	end
	vim.notify("Next build will use: " .. table.concat(extra_cflags, " "))
end, { desc = "Set extra -D flags for next build" })

require("overseer").register_template({
	name = "C/C++: build current file with extra -D flags",
	builder = function()
		local src = current_file()
		if not src then
			return {}
		end
		if #extra_cflags == 0 then
			return {
				cmd = { "sh", "-c", "echo 'no extra flags set — use <leader>bf first'" },
				components = { "default" },
			}
		end
		local is_cpp = src:match("%.cpp$") or src:match("%.cc$") or src:match("%.cxx$")
		local cmd = { is_cpp and "g++" or "gcc", "-g", "-O0", "-Wall", "-Wextra" }
		vim.list_extend(cmd, extra_cflags)
		vim.list_extend(cmd, { is_cpp and "-std=c++20" or "-std=c17", src, "-o", out_path("") })
		return {
			cmd = cmd,
			components = {
				{ "on_output_quickfix", open_on_error = true },
				"default",
			},
		}
	end,
})

