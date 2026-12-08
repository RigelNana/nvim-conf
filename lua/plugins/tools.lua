return {
	{
		"stevearc/overseer.nvim",
		cmd = { "OverseerRun", "OverseerToggle", "OverseerTaskAction", "OverseerShell", "OverseerRestartLast" },
		opts = {
			dap = true,
			output = { use_terminal = true },
			task_list = { direction = "bottom", min_height = 8, max_height = { 20, 0.35 } },
			disable_template_modules = {
				"overseer.template.npm", "overseer.template.cargo",
				"overseer.template.just", "overseer.template.mise",
			},
			component_aliases = {
				default = {
					"on_exit_set_status",
					"on_complete_notify",
					{ "open_output", direction = "dock", focus = false, on_start = "always" },
					{ "on_complete_dispose", require_view = { "SUCCESS", "FAILURE" } },
				},
			},
		},
		config = function(_, opts)
			local overseer = require("overseer")
			overseer.setup(opts)
			vim.api.nvim_create_user_command("OverseerRestartLast", function()
				local tasks = overseer.list_tasks()
				if tasks[1] then tasks[1]:restart(true) else vim.notify("No task to restart", vim.log.levels.WARN) end
			end, {})
		end,
	},
	{
		"nvim-neotest/neotest",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-neotest/nvim-nio",
			"nvim-treesitter/nvim-treesitter",
			"mrcjkb/rustaceanvim",
			"nvim-neotest/neotest-go",
			"nvim-neotest/neotest-python",
			"marilari88/neotest-vitest",
			"nvim-neotest/neotest-jest",
			"orjangj/neotest-ctest",
		},
		keys = {
			{ "<leader>tt", function() require("neotest").run.run() end, desc = "Run Nearest Test" },
			{ "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run Test File" },
			{ "<leader>ta", function() require("neotest").run.run(vim.fn.getcwd()) end, desc = "Run All Tests" },
			{ "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Debug Nearest Test" },
			{ "<leader>tl", function() require("neotest").run.run_last() end, desc = "Run Last Test" },
			{ "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Test Summary" },
			{ "<leader>to", function() require("neotest").output.open({ enter = true }) end, desc = "Test Output" },
			{ "<leader>tO", function() require("neotest").output_panel.toggle() end, desc = "Test Output Panel" },
			{ "<leader>tw", function() require("neotest").watch.toggle(vim.fn.expand("%")) end, desc = "Watch Test File" },
			{ "<leader>tx", function() require("neotest").run.stop() end, desc = "Stop Test" },
		},
		config = function()
			require("neotest").setup({
				adapters = {
					require("rustaceanvim.neotest"),
					require("neotest-go")({ recursive_run = true, args = { "-count=1" } }),
					require("neotest-python")({ dap = { justMyCode = false } }),
					require("neotest-vitest"),
					require("neotest-jest")({ jest_test_discovery = false }),
					require("neotest-ctest").setup({ dap_adapter = "codelldb" }),
				},
				output = { open_on_run = "short" },
			})
		end,
	},
	{
		"mistweaverco/kulala.nvim",
		ft = { "http", "rest" },
		keys = {
			{ "<leader>Rb", function() require("kulala").scratchpad() end, desc = "REST Scratchpad" },
			{ "<leader>Rs", function() require("kulala").run() end, mode = { "n", "v" }, desc = "Send Request" },
			{ "<leader>Ra", function() require("kulala").run_all() end, mode = { "n", "v" }, desc = "Send All Requests" },
			{ "<leader>Rr", function() require("kulala").replay() end, desc = "Replay Request" },
			{ "<leader>Rf", function() require("kulala").search() end, desc = "Find Request" },
			{ "<leader>Re", function() require("kulala").set_selected_env() end, desc = "Select REST Environment" },
			{ "<leader>Ri", function() require("kulala").inspect() end, desc = "Inspect Request" },
			{ "<leader>Rc", function() require("kulala").copy() end, desc = "Copy as cURL" },
			{ "<leader>RC", function() require("kulala").from_curl() end, desc = "Paste from cURL" },
		},
		opts = {
			global_keymaps = false,
			ui = { display_mode = "split", split_direction = "right" },
		},
	},
	{
		"kristijanhusak/vim-dadbod-ui",
		dependencies = {
			{ "tpope/vim-dadbod", lazy = true },
			{ "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = true },
		},
		cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
		keys = {
			{ "<leader>Du", "<cmd>DBUIToggle<cr>", desc = "Database UI" },
			{ "<leader>Da", "<cmd>DBUIAddConnection<cr>", desc = "Add Database Connection" },
			{ "<leader>Df", "<cmd>DBUIFindBuffer<cr>", desc = "Find Database Buffer" },
		},
		init = function()
			vim.g.db_ui_use_nerd_fonts = 1
			vim.g.db_ui_execute_on_save = 0
		end,
	},
	{
		"iamcco/markdown-preview.nvim",
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		ft = { "markdown" },
		build = function() vim.fn["mkdp#util#install"]() end,
		keys = {
			{ "<leader>lp", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Markdown Browser Preview" },
			{ "<leader>lm", "<cmd>RenderMarkdown buf_toggle<cr>", ft = "markdown", desc = "Markdown Inline Render" },
		},
		init = function()
			vim.g.mkdp_filetypes = { "markdown" }
			vim.g.mkdp_theme = "dark"
		end,
	},
	{
		"chomosuke/typst-preview.nvim",
		ft = "typst",
		version = "1.*",
		opts = {
			dependencies_bin = {
				tinymist = "tinymist",
			},
		},
		keys = {
			{ "<leader>lp", "<cmd>TypstPreviewToggle<cr>", ft = "typst", desc = "Typst Live Preview" },
			{ "<leader>lP", "<cmd>TypstPreviewSyncCursor<cr>", ft = "typst", desc = "Typst Sync Cursor" },
		},
	},
	{
		"MagicDuck/grug-far.nvim",
		cmd = "GrugFar",
		opts = { headerMaxWidth = 80 },
		keys = {
			{
				"<leader>sR",
				function()
					local grug = require("grug-far")
					local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
					grug.open({
						transient = true,
						prefills = {
							filesFilter = ext and ext ~= "" and "*." .. ext or nil,
						},
					})
				end,
				mode = { "n", "x" },
				desc = "Search and Replace (grug-far)",
			},
		},
	},
}
