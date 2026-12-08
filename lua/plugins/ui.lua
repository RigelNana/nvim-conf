return {
	{
		"nvim-mini/mini.icons",
		lazy = true,
		opts = {
			mock_nvim_web_devicons = true,
		},
		config = function(_, opts)
			require("mini.icons").setup(opts)
			require("mini.icons").mock_nvim_web_devicons()
		end,
	},
	{
		"gbprod/nord.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("nord").setup({})
			vim.cmd.colorscheme("nord")
		end,
	},
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		---@type snacks.Config
		opts = {
			dashboard = {
				enabled = true,
				width = 46,
				pane_gap = 6,
				preset = {
					header = [[
███╗   ██╗██╗   ██╗██╗███╗   ███╗
████╗  ██║██║   ██║██║████╗ ████║
██╔██╗ ██║██║   ██║██║██╔████╔██║
██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝]],
					keys = {
						{ icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
						{ icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
						{ icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
						{ icon = " ", key = "p", desc = "Projects", action = ":lua Snacks.picker.projects()" },
						{ icon = " ", key = "q", desc = "Quit Neovim", action = ":qa" },
					},
				},
				sections = {
					{ section = "header" },
					{ section = "keys", gap = 1, padding = 1 },
					{ text = "Space fp  Projects   Space e  Files   H/L  Buffers", align = "center", padding = 1 },
					{ section = "startup" },
					{ pane = 2, icon = " ", title = "Recent Files", section = "recent_files", limit = 7, indent = 2, padding = 1 },
					{ pane = 2, icon = " ", title = "Projects", section = "projects", limit = 7, indent = 2, padding = 1 },
				},
			},
			explorer = { enabled = true },
			indent = { enabled = true },
			input = { enabled = true },
			picker = {
				enabled = true,
				jump = { cmd = "edit" },
				sources = {
					explorer = {
						win = {
							list = {
								keys = {
									["-"] = "explorer_up",
									["<BS>"] = "explorer_up",
								},
							},
						},
					},
					projects = {
						dev = { "~/Documents" },
						max_depth = 4,
						patterns = {
							".git", "Cargo.toml", "go.mod", "CMakeLists.txt", "xmake.lua",
							"package.json", "moon.mod.json", "Makefile",
						},
						confirm = function(picker, item)
							picker:close()
							if not item then return end
							local persistence = require("persistence")
							if persistence.active() and #vim.fn.getbufinfo({ buflisted = 1 }) > 1 then
								persistence.save()
							end
							vim.cmd.tcd(item.file)
							if vim.fn.filereadable(persistence.current()) == 1 then
								persistence.load()
							else
								Snacks.picker.files()
							end
						end,
					},
				},
			},
			image = { enabled = true },
			notifier = { enabled = true },
			quickfile = { enabled = true },
			scope = { enabled = true },
			scroll = { enabled = false },
			statuscolumn = { enabled = true, left = { "mark", "sign" }, right = { "fold", "git" } },
			terminal = { enabled = true },
			words = { enabled = true },
		},
	},
	{
		"folke/persistence.nvim",
		event = "BufReadPre",
		opts = {},
	},
	{
		"stevearc/oil.nvim",
		---@module 'oil'
		---@type oil.SetupOpts
		opts = {
			keymaps = {
				["-"] = "actions.parent",
				["<BS>"] = "actions.parent",
			},
		},
		dependencies = { "nvim-mini/mini.icons" },
		lazy = false,
	},
	{
		"folke/noice.nvim",
		event = "VeryLazy",
		opts = {
			-- 1. 核心逻辑：让所有的浮窗和文档支持换行
			views = {
				notify = {
					replace = true, -- 相同消息不重复弹出
					merge = true, -- 合并相同消息
					win_options = {
						wrap = true, -- 开启换行
						linebreak = true, -- 不在单词中间断开
					},
				},
				popup = {
					win_options = {
						wrap = true,
						linebreak = true,
					},
				},
				hover = {
					border = { style = "rounded" },
					position = { row = 2, col = 2 },
					size = { max_height = 28 },
					win_options = {
						wrap = true, -- 开启换行
						linebreak = true, -- 不在单词中间断行
					},
				},
			},
			-- 2. LSP 配置：确保 Noice 接管 LSP 的悬浮文档
			lsp = {
				override = {
					["vim.lsp.util.convert_input_to_markdown_lines"] = true,
					["vim.lsp.util.extract_input_to_markdown_lines"] = true,
					["cmp.entry.get_documentation"] = true,
				},
				hover = { enabled = true },
				signature = { enabled = true }, -- 参数提示也启用
			},
			-- 3. 预设：开启 Noice 标志性的现代 UI
			presets = {
				bottom_search = true, -- 经典的底部搜索（如果习惯屏幕中间可以设为 false）
				command_palette = true, -- 输入命令时，命令行会浮动在屏幕上方
				long_message_to_split = true, -- 超过一定长度的消息会自动进入分屏，不再挡路
				inc_rename = true, -- 联动 inc-rename.nvim 实时浮窗预览
				lsp_doc_border = true, -- 给文档加上漂亮的边框
			},
		},
		dependencies = {
			"MunifTanjim/nui.nvim",
		},
	},
	{
		"Bekaboo/dropbar.nvim",
		event = "VeryLazy",
		dependencies = {
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
			"nvim-mini/mini.icons",
		},
		keys = {
			{
				"<leader>bd",
				function()
					require("dropbar.api").pick()
				end,
				desc = "Winbar Pick (Breadcrumbs)",
			},
		},
	},
	{
		"akinsho/bufferline.nvim",
		event = "VeryLazy",
		keys = {
			{ "<leader>bp", "<Cmd>BufferLinePick<CR>", desc = "Buffer Picker" },
			{ "[b", "<Cmd>BufferLineCyclePrev<CR>", desc = "Prev Buffer" },
			{ "]b", "<Cmd>BufferLineCycleNext<CR>", desc = "Next Buffer" },
		},
		opts = {
			highlights = {
				fill = { bg = { attribute = "bg", highlight = "Normal" } },
			},
			options = {
				mode = "buffers",
				close_command = function(bufnr)
					Snacks.bufdelete(bufnr)
				end,
				right_mouse_command = function(bufnr)
					Snacks.bufdelete(bufnr)
				end,
				separator_style = { "", "" },
				show_buffer_close_icons = true,
				diagnostics_indicator = function(count, level, _, context)
					if context.buffer:current() then return "" end
					local icon = level:match("error") and " " or " "
					return " " .. icon .. count
				end,
				show_close_icon = true,
				diagnostics = "nvim_lsp", -- 标签页上直接显示诊断图标
				always_show_bufferline = true,
				offsets = {
					{
						filetype = "oil", -- 针对你用的 oil.nvim 做偏移
						text = "File Explorer",
						text_align = "left",
						separator = true,
					},
				},
			},
		},
	},
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		init = function()
			vim.g.lualine_laststatus = vim.o.laststatus
			if vim.g.lualine_laststatus == 3 then
				vim.o.laststatus = 0
			end
		end,
		opts = function()
			local icons = {
				diagnostics = {
					Error = " ",
					Warn = " ",
					Hint = "󰠠 ",
					Info = " ",
				},
				git = {
					added = " ",
					modified = " ",
					removed = " ",
				},
			}

			return {
				options = {
					theme = "nord",
					globalstatus = true,
					refresh = { statusline = 80, refresh_time = 16 },
					disabled_filetypes = { statusline = { "dashboard", "alpha", "snacks_dashboard" } },
					component_separators = { left = "｜", right = "｜" },
					section_separators = { left = "", right = "" },
				},
				sections = {
					lualine_a = { { "mode", separator = { left = "" }, right_padding = 2 } },
					lualine_b = { "branch", { "diff", symbols = icons.git } },
					lualine_c = {
						{
							"diagnostics",
							symbols = icons.diagnostics,
						},
						{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
						{ "filename", path = 1 },
						-- DAP 调试状态
						{
							function()
								local status = require("dap").status()
								if status and status ~= "" then
									return " " .. status
								end
								return ""
							end,
							cond = function()
								return package.loaded["dap"] and require("dap").status() ~= ""
							end,
							color = { fg = "#A3BE8C", gui = "bold" },
						},
					},
					lualine_x = {
						-- 搜索计数
						{ "searchcount", color = { fg = "#EBCB8B" } },
						-- Noice 命令
						{
							function()
								return require("noice").api.status.command.get()
							end,
							cond = function()
								return package.loaded["noice"] and require("noice").api.status.command.has()
							end,
							color = { fg = "#EBCB8B" },
						},
						-- Xmake target(mode)
						{
							function()
								if not vim.g.loaded_xmake then return "" end
								local ok, Info = pcall(require, "xmake.info")
								if not ok then return "" end
								if Info.mode.current == "" then return "" end
								if Info.target.current == "" then return "Xmake: No Target" end
								return ("🔨 %s(%s)"):format(Info.target.current, Info.mode.current)
							end,
							color = { fg = "#A3BE8C", gui = "bold" },
						},
						{
							"lsp_status",
							icon = "󰒋",
							symbols = {
								spinner = { "󰄰", "󰪞", "󰪟", "󰪠", "󰪢", "󰪣", "󰪤", "󰪥" },
								done = "󰄬",
								separator = " ",
							},
						},
						-- 文件编码 (非 utf-8 时才显示)
						{
							"encoding",
							fmt = string.upper,
							cond = function()
								return vim.bo.fileencoding ~= "" and vim.bo.fileencoding ~= "utf-8"
							end,
							color = { fg = "#BF616A" },
						},
						-- 文件大小
						{
							function()
								local file = vim.fn.expand("%:p")
								if file == "" or file == nil then return "" end
								local size = vim.fn.getfsize(file)
								if size <= 0 then return "" end
								local suffixes = { "B", "K", "M", "G" }
								local i = 1
								while size > 1024 and i < #suffixes do
									size = size / 1024
									i = i + 1
								end
								return string.format("%.0f%s", size, suffixes[i])
							end,
							color = { fg = "#81A1C1" },
						},
						{
							function()
								local root = Snacks.git.get_root()
								return root and (" " .. vim.fn.fnamemodify(root, ":t")) or ""
							end,
							color = { fg = "#A3BE8C", gui = "bold" },
						},
					},
					lualine_y = { "progress" },
					lualine_z = { { "location", separator = { right = "" }, left_padding = 2 } },
				},
			}
		end,
	},
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			signs = {
				add = { text = "▎" },
				change = { text = "▎" },
				delete = { text = "" },
				topdelete = { text = "" },
				changedelete = { text = "▎" },
				untracked = { text = "▎" },
			},
			signs_staged = {
				add = { text = "▎" },
				change = { text = "▎" },
				delete = { text = "" },
				topdelete = { text = "" },
				changedelete = { text = "▎" },
			},
			current_line_blame = true,
			current_line_blame_opts = {
				virt_text = true,
				virt_text_pos = "eol",
				delay = 300,
				ignore_whitespace = false,
			},
			current_line_blame_formatter = "  <author>, <author_time:%R> · <summary>",
			on_attach = function(bufnr)
				local gs = require("gitsigns")
				local map = vim.keymap.set
				map("n", "]h", gs.next_hunk, { buffer = bufnr, desc = "Next Hunk" })
				map("n", "[h", gs.prev_hunk, { buffer = bufnr, desc = "Prev Hunk" })
				map("n", "<leader>gs", gs.stage_hunk, { buffer = bufnr, desc = "Stage Hunk" })
				map("n", "<leader>gr", gs.reset_hunk, { buffer = bufnr, desc = "Reset Hunk" })
				map("n", "<leader>gp", gs.preview_hunk, { buffer = bufnr, desc = "Preview Hunk" })
				map("n", "<leader>gb", function()
					gs.blame_line({ full = true })
				end, { buffer = bufnr, desc = "Blame Line (Full)" })
				map("n", "<leader>gt", gs.blame, { buffer = bufnr, desc = "Blame File (Sidebar)" })
				map("n", "<leader>ub", gs.toggle_current_line_blame, { buffer = bufnr, desc = "Toggle Inline Git Blame" })
				map("n", "<leader>gd", gs.diffthis, { buffer = bufnr, desc = "Diff This" })
			end,
		},
	},
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "classic",
			delay = 250,
			layout = { width = { min = 22 }, spacing = 3 },
			win = {
				height = { min = 8, max = 0.45 },
				col = 0,
				row = math.huge,
				no_overlap = false,
				border = "single",
				padding = { 1, 2 },
				title = true,
				title_pos = "center",
			},
			icons = { breadcrumb = "»", separator = "›", group = "󰉋 " },
			spec = {
				{ "<leader>a", group = "AI (OMP)", icon = "󰚩 " },
				{ "<leader>b", group = "Buffers", icon = "󰓩 " },
				{ "<leader>c", group = "Code", icon = "󰅩 " },
				{ "<leader>cg", group = "Go", icon = " " },
				{ "<leader>cm", group = "CMake", icon = " " },
				{ "<leader>d", group = "Debug", icon = "󰃤 " },
				{ "<leader>D", group = "Database", icon = "󰆼 " },
				{ "<leader>f", group = "Find / Files", icon = " " },
				{ "<leader>g", group = "Git", icon = "󰊢 " },
				{ "<leader>m", group = "Macro / Inspect", icon = "󰘦 " },
				{ "<leader>l", group = "Launch / Preview", icon = "󰐊 " },
				{ "<leader>n", group = "Packages", icon = "󰏗 " },
				{ "<leader>np", group = "Node Packages", icon = " " },
				{ "<leader>p", group = "Projects / Sessions", icon = " " },
				{ "<leader>o", group = "Tasks", icon = "󰑮 " },
				{ "<leader>r", group = "Rust", icon = " " },
				{ "<leader>rc", group = "Crates", icon = "󰏗 " },
				{ "<leader>s", group = "Search", icon = "󰍉 " },
				{ "<leader>u", group = "Toggles", icon = "󰔡 " },
				{ "<leader>R", group = "REST", icon = "󰖟 " },
				{ "<leader>t", group = "Tests", icon = "󰙨 " },
				{ "<leader>W", proxy = "<c-w>", group = "Windows", icon = "󰖲 " },
				{ "<leader>x", group = "Xmake", icon = "󱓞 " },
				{ "<leader>v", group = "Remote / Containers", icon = "󰢹 " },
				{ "<leader>z", group = "Focus", icon = "󰈈 " },
			},
		},
	},
	{
		"folke/todo-comments.nvim",
		event = { "BufReadPost", "BufNewFile" },
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {},
		keys = {
			{ "]t", function() require("todo-comments").jump_next() end, desc = "Next TODO" },
			{ "[t", function() require("todo-comments").jump_prev() end, desc = "Prev TODO" },
			{ "<leader>st", "<cmd>Trouble todo toggle<cr>", desc = "TODO (Trouble)" },
		},
	},
	{
		"NvChad/nvim-colorizer.lua",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			user_default_options = {
				css = true,
				tailwind = true,
				mode = "virtualtext",
				virtualtext = "■",
			},
			filetypes = { "css", "scss", "html", "javascript", "typescript", "typescriptreact", "javascriptreact", "lua", "vue" },
		},
	},
	{
		"sindrets/diffview.nvim",
		cmd = { "DiffviewOpen", "DiffviewFileHistory" },
		keys = {
			{ "<leader>gD", "<cmd>DiffviewOpen<cr>", desc = "Diffview Open" },
			{ "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File History" },
		},
		opts = {},
	},
	{
		"isakbm/gitgraph.nvim",
		dependencies = { "sindrets/diffview.nvim" },
		opts = {
			git_cmd = "git",
			symbols = {
				merge_commit = "◇",
				commit = "●",
				merge_commit_end = "◇",
				commit_end = "●",
			},
			format = {
				timestamp = "%Y-%m-%d %H:%M",
				fields = { "hash", "timestamp", "author", "branch_name", "tag" },
			},
			hooks = {
				on_select_commit = function(commit)
					vim.cmd("DiffviewOpen " .. commit.hash .. "^!")
				end,
				on_select_range_commit = function(from, to)
					vim.cmd("DiffviewOpen " .. from.hash .. "~1.." .. to.hash)
				end,
			},
		},
		keys = {
			{
				"<leader>gG",
				function()
					if vim.bo.filetype == "gitgraph" then
						if #vim.api.nvim_list_tabpages() > 1 then
							vim.cmd("tabclose")
						else
							vim.cmd("b#")
						end
						return
					end
					if not Snacks.git.get_root() then
						vim.notify("Not inside a git repository", vim.log.levels.WARN)
						return
					end
					vim.cmd("tabnew")
					require("gitgraph").draw({}, { all = true, max_count = 5000 })
					local buf = vim.api.nvim_get_current_buf()
					vim.keymap.set("n", "q", function()
						if #vim.api.nvim_list_tabpages() > 1 then
							vim.cmd("tabclose")
						else
							vim.cmd("b#")
						end
					end, { buffer = buf, silent = true, desc = "Close Git Graph" })
				end,
				desc = "Git Graph (All Branches)",
			},
		},
	},
}
