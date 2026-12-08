return {
	{
		"folke/flash.nvim",
		event = "VeryLazy",
		---@type Flash.Config
		opts = {},
		keys = {
			{ "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
			{ "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
			{ "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
			{ "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
		},
	},

	{ "nvim-mini/mini.ai", version = false, event = "VeryLazy", opts = {} },
	{ "nvim-mini/mini.surround", version = false, event = "VeryLazy", opts = {} },
	{
		"folke/ts-comments.nvim",
		opts = {},
		event = "VeryLazy",
		enabled = vim.fn.has("nvim-0.10.0") == 1,
	},
	{
		"MeanderingProgrammer/render-markdown.nvim",
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" }, -- if you use standalone mini plugins
		---@module 'render-markdown'
		---@type render.md.UserConfig
		opts = {
			file_types = { "markdown" },
		},
		ft = { "markdown" },
	},
	{
		"folke/trouble.nvim",
		opts = {}, -- 使用默认配置
		cmd = "Trouble",
		keys = {
			{ "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
			{ "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols (Trouble)" },
		},
	},
	{
		"stevearc/conform.nvim",
		keys = {
			{
				-- 手动格式化 (Normal 模式)
				"<leader>cf",
				function()
					require("conform").format({ async = true, lsp_fallback = true })
				end,
				mode = "",
				desc = "Format buffer",
			},
			{
				"<leader>uf",
				function()
					vim.g.disable_autoformat = not vim.g.disable_autoformat
					vim.notify("Auto format " .. (vim.g.disable_autoformat and "disabled" or "enabled"))
				end,
				desc = "Toggle Auto Format",
			},
			{
				"<leader>uF",
				function()
					vim.b.disable_autoformat = not vim.b.disable_autoformat
					vim.notify("Buffer auto format " .. (vim.b.disable_autoformat and "disabled" or "enabled"))
				end,
				desc = "Toggle Buffer Auto Format",
			},
		},
		opts = {

			formatters_by_ft = {
				go = { "gofmt" },
				rust = { "rustfmt" },
				c = { "clang-format" },
				cpp = { "clang-format" },
				python = { "ruff_format" },
				javascript = { "oxfmt" },
				javascriptreact = { "oxfmt" },
				typescript = { "oxfmt" },
				typescriptreact = { "oxfmt" },
				json = { "oxfmt" },
				css = { "oxfmt" },
				html = { "oxfmt" },
				markdown = { "oxfmt" },
				typst = { "typstyle" },
				["_"] = { "trim_whitespace" },
			},
			formatters = {
				oxfmt = { command = "oxfmt" },
				ruff_format = {
					command = require("config.tools").executable("ruff", "charliermarsh.ruff-*", "bundled/libs/bin/ruff"),
				},
			},
			format_on_save = function(bufnr)
				-- 如果设置了全局或缓冲区禁用，则退出
				if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
					return
				end
				return { timeout_ms = 500, lsp_fallback = true }
			end,
		},
	},
	{
		"rachartier/tiny-inline-diagnostic.nvim",
		event = "LspAttach", -- 只有开启 LSP 时才加载
		priority = 1000, -- 确保在颜色主题后加载
		config = function()
			require("tiny-inline-diagnostic").setup({
				-- 这里的配置能完美解决你说的“重叠”问题
				preset = "modern", -- 现代风格
				options = {
					-- 这一行很关键：如果一行有多个错误，它会全部显示，而不是重叠
					multiple_diag_under_cursor = true,
					-- 诊断信息的显示格式
					format = function(diag)
						return diag.message
					end,
				},
			})

			-- 关键步骤：关闭原生的虚拟文本，否则会显示两份，造成混乱
			vim.diagnostic.config({ virtual_text = false })
		end,
	},
	{
		"nvim-mini/mini.pairs",
		version = false,
		event = "InsertEnter",
		opts = {
			mappings = {
				-- 括号：右边是字母/数字时不配对
				["("] = { action = "open", pair = "()", neigh_pattern = ".[^%w]" },
				["["] = { action = "open", pair = "[]", neigh_pattern = ".[^%w]" },
				["{"] = { action = "open", pair = "{}", neigh_pattern = ".[^%w]" },
				[")"] = { action = "close", pair = "()", neigh_pattern = ".[^%w]" },
				["]"] = { action = "close", pair = "[]", neigh_pattern = ".[^%w]" },
				["}"] = { action = "close", pair = "{}", neigh_pattern = ".[^%w]" },
				-- 引号：左右都不是字母/数字时才配对
				['"'] = { action = "closeopen", pair = '""', neigh_pattern = "[^%w][^%w]", register = { cr = false } },
				["'"] = { action = "closeopen", pair = "''", neigh_pattern = "[^%w][^%w]", register = { cr = false } },
				["`"] = { action = "closeopen", pair = "``", neigh_pattern = "[^%w][^%w]", register = { cr = false } },
			},
		},
	},
	{
		"ThePrimeagen/vim-be-good",
		cmd = "VimBeGood",
	},
	{
		"smjonas/inc-rename.nvim",
		cmd = "IncRename",
		opts = {},
	},
	{
		"nguyenvukhang/nvim-toggler",
		event = { "BufReadPost", "BufNewFile" },
		opts = { remove_default_keybinds = true },
		keys = {
			{ "<C-g>", function() require("nvim-toggler").toggle() end, mode = { "n", "v" }, desc = "Toggle word (true/false)" },
		},
	},
	{
		"folke/zen-mode.nvim",
		cmd = "ZenMode",
		keys = {
			{ "<leader>z", "<cmd>ZenMode<cr>", desc = "Zen Mode" },
		},
		opts = {},
	},
	{
		"stevearc/stickybuf.nvim",
		event = "VeryLazy",
		opts = {
			get_auto_pin = function(bufnr)
				local dominated_fts = {
					"dapui_watches", "dapui_stacks", "dapui_breakpoints",
					"dapui_scopes", "dapui_console", "dap-repl",
				}
				local ft = vim.bo[bufnr].filetype
				if vim.tbl_contains(dominated_fts, ft) then
					return "filetype"
				end
				return require("stickybuf").should_auto_pin(bufnr)
			end,
		},
	},
	{
		"ethanholz/nvim-lastplace",
		lazy = false,
		opts = {},
	},
	{
		"h-hg/fcitx.nvim",
		event = "InsertEnter",
		cond = function()
			return vim.fn.executable("fcitx5-remote") == 1 or vim.fn.executable("fcitx-remote") == 1
		end,
	},
	{
		"saecki/crates.nvim",
		event = { "BufReadPost Cargo.toml", "BufNewFile Cargo.toml" },
		opts = {
			completion = {
				cmp = { enabled = false },
				crates = { enabled = true },
			},
			lsp = {
				enabled = true,
				actions = true,
				completion = true,
				hover = true,
			},
		},
		keys = {
			{ "<leader>rcu", function() require("crates").upgrade_all_crates() end, desc = "Upgrade All Crates" },
			{ "<leader>rcU", function() require("crates").update_all_crates() end, desc = "Update All Crates" },
			{ "<leader>rci", function() require("crates").show_crate_popup() end, desc = "Crate Info" },
			{ "<leader>rcf", function() require("crates").show_features_popup() end, desc = "Crate Features" },
			{ "<leader>rcd", function() require("crates").show_dependencies_popup() end, desc = "Crate Dependencies" },
			{ "<leader>rcv", function() require("crates").show_versions_popup() end, desc = "Crate Versions" },
			{ "<leader>rcr", function() require("crates").reload() end, desc = "Reload Crates" },
			{ "<leader>rco", function() require("crates").open_documentation() end, desc = "Open Crate Docs" },
			{ "<leader>rcR", function() require("crates").open_repository() end, desc = "Open Crate Repository" },
		},
	},
	{
		"vuki656/package-info.nvim",
		dependencies = { "MunifTanjim/nui.nvim" },
		event = "BufRead package.json",
		opts = {
			colors = { up_to_date = "#A3BE8C", outdated = "#BF616A" },
			hide_up_to_date = true,
		},
		keys = {
			{ "<leader>nps", function() require("package-info").show() end, desc = "Show Package Versions" },
			{ "<leader>npu", function() require("package-info").update() end, desc = "Update Package" },
			{ "<leader>npd", function() require("package-info").delete() end, desc = "Delete Package" },
			{ "<leader>npi", function() require("package-info").install() end, desc = "Install Package" },
			{ "<leader>npc", function() require("package-info").change_version() end, desc = "Change Version" },
		},
	},
	{
		"tiagovla/scope.nvim",
		event = "VeryLazy",
		opts = {},
	},
}
