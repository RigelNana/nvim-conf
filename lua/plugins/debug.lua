return {
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"rcarriga/nvim-dap-ui",
			"nvim-neotest/nvim-nio",
			"theHamsta/nvim-dap-virtual-text",
			{
				"mxsdev/nvim-dap-vscode-js",
				dependencies = {
					{
						"microsoft/vscode-js-debug",
						build = "PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 npm install --ignore-scripts --legacy-peer-deps && npx gulp vsDebugServerBundle && mv dist out",
					},
				},
			},
		},
		keys = {
			{ "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
			{ "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, desc = "Conditional Breakpoint" },
			{ "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
			{ "<leader>do", function() require("dap").step_over() end, desc = "Step Over" },
			{ "<leader>dO", function() require("dap").step_out() end, desc = "Step Out" },
			{ "<leader>dc", function() require("dap").continue() end, desc = "Start/Continue" },
			{ "<leader>dl", function() require("dap").run_last() end, desc = "Run Last" },
			{ "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
			{ "<leader>du", function() require("dapui").toggle() end, desc = "Toggle DAP UI" },
			{ "<leader>de", function() require("dapui").eval() end, desc = "Eval", mode = { "n", "v" } },
			{ "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
			{ "<leader>dq", function()
				require("dap").terminate()
				require("dapui").close()
				vim.schedule(function()
					local pre = _G._dap_pre_debug_bufs or {}
					for _, buf in ipairs(vim.api.nvim_list_bufs()) do
						if not vim.api.nvim_buf_is_valid(buf) or pre[buf] then goto continue end
						local name = vim.api.nvim_buf_get_name(buf) or ""
						local ft = vim.bo[buf].filetype or ""
						if ft:match("^dap") or name:match("dap%-src") or name:match("dap%-")
							or name:match("%.rustup/") or name:match("%.cargo/registry/") then
							for _, win in ipairs(vim.fn.win_findbuf(buf)) do
								pcall(vim.api.nvim_win_close, win, true)
							end
							pcall(vim.api.nvim_buf_delete, buf, { force = true })
						end
						::continue::
					end
				end)
			end, desc = "Quit Debug (close all)" },
		},
		config = function()
			local dap = require("dap")
			local dapui = require("dapui")
			local function project_root(markers)
				return vim.fs.root(0, markers) or vim.fs.root(0, ".git") or vim.fn.getcwd()
			end

			require("dap-vscode-js").setup({
				debugger_path = vim.fn.stdpath("data") .. "/lazy/vscode-js-debug",
				adapters = { "pwa-node", "pwa-chrome" },
			})

			-- UI setup
			dapui.setup({
				icons = { expanded = "▾", collapsed = "▸", current_frame = "▸" },
				layouts = {
					{
						elements = {
							{ id = "scopes", size = 0.35 },
							{ id = "breakpoints", size = 0.15 },
							{ id = "stacks", size = 0.25 },
							{ id = "watches", size = 0.25 },
						},
						size = 40,
						position = "left",
					},
					{
						elements = {
							{ id = "repl", size = 0.5 },
							{ id = "console", size = 0.5 },
						},
						size = 0.25,
						position = "bottom",
					},
				},
			})

			-- Virtual text
			require("nvim-dap-virtual-text").setup({})

			-- 自动打开 DAP UI
			dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end

			-- 记录调试前已打开的 buffer (存全局供 leader-dq 使用)
			dap.listeners.before.event_initialized["record_bufs"] = function()
				_G._dap_pre_debug_bufs = {}
				for _, buf in ipairs(vim.api.nvim_list_bufs()) do
					if vim.api.nvim_buf_is_loaded(buf) then
						_G._dap_pre_debug_bufs[buf] = true
					end
				end
			end

			-- Breakpoint icons (新 API)
			vim.api.nvim_set_hl(0, "DapBreakpoint", { fg = "#BF616A" })
			vim.api.nvim_set_hl(0, "DapBreakpointCondition", { fg = "#EBCB8B" })
			vim.api.nvim_set_hl(0, "DapLogPoint", { fg = "#88C0D0" })
			vim.api.nvim_set_hl(0, "DapStopped", { fg = "#A3BE8C" })
			vim.api.nvim_set_hl(0, "DapStoppedLine", { bg = "#2E3440" })

			vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" })
			vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DapBreakpointCondition", linehl = "", numhl = "" })
			vim.fn.sign_define("DapLogPoint", { text = "◉", texthl = "DapLogPoint", linehl = "", numhl = "" })
			vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DapStopped", linehl = "DapStoppedLine", numhl = "" })

			-- C/C++/Rust adapter (codelldb)
			dap.adapters.codelldb = {
				type = "server",
				port = "${port}",
				executable = {
					command = "codelldb",
					args = { "--port", "${port}" },
				},
			}

			-- 自动扫描 build 目录找可执行文件
			local function is_elf(filepath)
				local f = io.open(filepath, "rb")
				if not f then return false end
				local magic = f:read(4)
				f:close()
				return magic == "\x7fELF"
			end

			local function pick_executable()
				local cwd = project_root({ "Cargo.toml", "xmake.lua", "CMakeLists.txt", ".git" })
				local cmd = "find " .. vim.fn.shellescape(cwd)
					.. " -maxdepth 6 -type f"
					.. " \\( -path '*/build/*' -o -path '*/target/*' -o -path '*/bin/*' -o -path '*/cmake-build-*/*' \\)"
					.. " ! -path '*/.build_cache/*' ! -path '*/CMakeFiles/*' ! -path '*/.xmake/*'"
					.. " ! -name '*.o' ! -name '*.d' ! -name '*.a' ! -name '*.so' ! -name '*.cmake'"
					.. " ! -name '*.json' ! -name '*.lua' ! -name '*.txt' ! -name '*.ninja' ! -name '*.log'"
					.. " 2>/dev/null"
				local all_files = vim.fn.systemlist(cmd)
				local executables = {}
				for _, f in ipairs(all_files) do
					if f ~= "" and is_elf(f) then
						table.insert(executables, f)
					end
				end
				if #executables == 1 then
					return executables[1]
				elseif #executables > 1 then
					-- 优先 debug 版本
					table.sort(executables, function(a, b)
						local a_dbg = a:match("debug") and 1 or 0
						local b_dbg = b:match("debug") and 1 or 0
						return a_dbg > b_dbg
					end)
					return coroutine.create(function(co)
						vim.ui.select(executables, { prompt = "Select executable:" }, function(choice)
							if choice then
								coroutine.resume(co, choice)
							else
								coroutine.resume(co, vim.fn.input("Path to executable: ", cwd .. "/build/"))
							end
						end)
					end)
				else
					return coroutine.create(function(co)
						vim.ui.input({ prompt = "Path to executable: ", default = cwd .. "/build/" }, function(input)
							if input and input ~= "" then
								coroutine.resume(co, input)
							end
						end)
					end)
				end
			end

			-- C/C++ configurations
			dap.configurations.cpp = {
				{
					name = "Launch",
					type = "codelldb",
					request = "launch",
					program = pick_executable,
					cwd = function() return project_root({ "xmake.lua", "CMakeLists.txt", ".git" }) end,
					stopOnEntry = false,
					terminal = "integrated",
					preLaunchTask = "C++: Build",
				},
			}
			dap.configurations.c = dap.configurations.cpp

			local node_configurations = {
				{
					name = "Launch Current File",
					type = "pwa-node",
					request = "launch",
					program = "${file}",
					cwd = function() return project_root({ "package.json", ".git" }) end,
					sourceMaps = true,
					console = "integratedTerminal",
				},
				{
					name = "Debug Vite in Chrome",
					type = "pwa-chrome",
					request = "launch",
					url = "http://localhost:1420",
					webRoot = function() return project_root({ "package.json", ".git" }) end,
					preLaunchTask = "TypeScript: Vite Dev",
					sourceMaps = true,
				},
				{
					name = "Attach Node Process",
					type = "pwa-node",
					request = "attach",
					processId = require("dap.utils").pick_process,
					cwd = function() return project_root({ "package.json", ".git" }) end,
				},
			}
			for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact" }) do
				dap.configurations[ft] = node_configurations
			end

			local debugpy = require("config.tools").extension("ms-python.debugpy-*", "bundled/libs")
			dap.adapters.python = {
				type = "executable",
				command = "python3",
				args = { "-m", "debugpy.adapter" },
				options = debugpy and { env = { PYTHONPATH = debugpy } } or nil,
			}
			dap.configurations.python = {
				{
					name = "Launch Current File",
					type = "python",
					request = "launch",
					program = "${file}",
					console = "integratedTerminal",
					cwd = function() return project_root({ "pixi.toml", "pixi.lock", "uv.toml", "uv.lock", "pyproject.toml", "setup.cfg", "requirements.txt" }) end,
					pythonPath = function()
						local root = project_root({ "pixi.toml", "pixi.lock", "uv.toml", "uv.lock", "pyproject.toml", "setup.cfg", "requirements.txt" })
						for _, path in ipairs({ vim.env.VIRTUAL_ENV, root .. "/.venv", root .. "/venv" }) do
							if path and vim.uv.fs_stat(path .. "/bin/python") then return path .. "/bin/python" end
						end
						return "python3"
					end,
				},
			}
			dap.configurations.rust = {
				{
					name = "Launch Cargo Binary",
					type = "codelldb",
					request = "launch",
					program = pick_executable,
					cwd = function() return project_root({ "Cargo.toml", ".git" }) end,
					preLaunchTask = "Rust: Build",
					stopOnEntry = false,
				},
			}

			-- Go adapter (delve)
			dap.adapters.delve = {
				type = "server",
				port = "${port}",
				executable = {
					command = "dlv",
					args = { "dap", "-l", "127.0.0.1:${port}" },
				},
			}

			dap.configurations.go = {
				{
					type = "delve",
					name = "Launch",
					request = "launch",
					program = "${file}",
				},
				{
					type = "delve",
					name = "Launch Package",
					request = "launch",
					program = function() return project_root({ "go.work", "go.mod", ".git" }) end,
					preLaunchTask = "Go: Build",
					cwd = function() return project_root({ "go.work", "go.mod", ".git" }) end,
				},
				{
					type = "delve",
					name = "Launch (test)",
					request = "launch",
					mode = "test",
					program = "./${relativeFileDirname}",
				},
			}
		end,
	},
}
