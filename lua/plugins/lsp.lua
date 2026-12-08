return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			-- 统一为所有 LSP 注入 blink.cmp 补全能力
			vim.lsp.config("*", {
				capabilities = require("blink.cmp").get_lsp_capabilities(),
			})

			local servers = {
				"lua_ls",
				"clangd",
				"gopls",
				"pyrefly",
				"ruff",
				"oxlint",
				"neocmake",
				"tinymist",
				"markdown_oxide",
				"taplo",
				"yamlls",
			}

			-- [Lua]
			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						diagnostics = { globals = { "vim" } },
						completion = { callSnippet = "Replace" },
					},
				},
			})

			local tools = require("config.tools")
			local pyrefly_bin = tools.executable("pyrefly", "meta.pyrefly-*", "bin/pyrefly")
			local ruff_bin = tools.executable("ruff", "charliermarsh.ruff-*", "bundled/libs/bin/ruff")
			local oxlint_bin = vim.fn.exepath("oxlint")
			vim.lsp.config("pyrefly", {
				cmd = { pyrefly_bin, "lsp" },
			})
			vim.lsp.config("ruff", {
				cmd = { ruff_bin, "server" },
			})
			vim.lsp.config("oxlint", {
				cmd = { oxlint_bin ~= "" and oxlint_bin or "oxlint", "--lsp" },
				root_dir = function(bufnr, on_dir)
					on_dir(vim.fs.root(bufnr, { "package.json", "tsconfig.json", ".git" }))
				end,
			})
			vim.lsp.config("neocmake", {
				cmd = { "neocmakelsp", "stdio" },
				root_markers = { "CMakeLists.txt", "CMakePresets.json", ".git" },
				init_options = {
					format = { enable = true },
					lint = { enable = true },
					scan_cmake_in_package = true,
				},
			})

			-- [Typst]
			vim.lsp.config("tinymist", {
				settings = {
					formatterMode = "typstyle",
					exportPdf = "never",
					semanticTokens = "disable",
				},
			})

			-- [Rust] managed by rustaceanvim, no need to configure here

			-- [Go]
			vim.lsp.config("gopls", {
				settings = {
					gopls = {
						analyses = { unusedparams = true },
						staticcheck = true,
					},
				},
			})

			-- [C/C++]
			vim.lsp.config("clangd", {
				cmd = {
					"clangd",
					"--background-index",
					"--clang-tidy",
					"--header-insertion=iwyu",
					"--completion-style=detailed",
					"--function-arg-placeholders=1",
					"--fallback-style=llvm",
					"--pch-storage=memory",
					"--all-scopes-completion",
					"--ranking-model=heuristics",
				},
			})

			local icons = {
				Error = " ",
				Warn = " ",
				Hint = "󰠠 ",
				Info = " ",
			}

			vim.diagnostic.config({
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = icons.Error,
						[vim.diagnostic.severity.WARN] = icons.Warn,
						[vim.diagnostic.severity.HINT] = icons.Hint,
						[vim.diagnostic.severity.INFO] = icons.Info,
					},
				},
				update_in_insert = false,
				virtual_text = false,
				severity_sort = true,
			})

			for _, server in ipairs(servers) do
				vim.lsp.enable(server)
			end
		end,
	},
	{
		"folke/lazydev.nvim",
		ft = "lua", -- only load on lua files
		opts = {
			library = {
				-- See the configuration section for more details
				-- Load luvit types when the `vim.uv` word is found
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},
	{
		"saghen/blink.cmp",
		-- optional: provides snippets for the snippet source
		dependencies = { "rafamadriz/friendly-snippets" },

		-- use a release tag to download pre-built binaries
		version = "1.*",
		-- AND/OR build from source, requires nightly: https://rust-lang.github.io/rustup/concepts/channels.html#working-with-nightly-rust
		-- build = 'cargo build --release',
		-- If you use nix, you can build from source using latest nightly rust with:
		-- build = 'nix run .#build-plugin',

		---@module 'blink.cmp'
		---@type blink.cmp.Config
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
			keymap = { preset = "super-tab" },

			appearance = {
				nerd_font_variant = "mono",
			},

			completion = {
				documentation = { auto_show = true, auto_show_delay_ms = 200 },
			},

			cmdline = {
				enabled = true,
				keymap = {
					preset = "super-tab",
					["<CR>"] = {},
				},
			},

			-- Default list of enabled providers defined so that you can extend it
			-- elsewhere in your config, without redefining it, due to `opts_extend`
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
				per_filetype = {
					lua = { inherit_defaults = true, "lazydev" },
					moonbit = { inherit_defaults = true, "mooncake" },
					json = { inherit_defaults = true, "mooncake" },
					sql = { "dadbod", "snippets", "buffer" },
					mysql = { "dadbod", "snippets", "buffer" },
					plsql = { "dadbod", "snippets", "buffer" },
				},
				providers = {
					lazydev = {
						name = "LazyDev",
						module = "lazydev.integrations.blink",
						score_offset = 100,
					},
					mooncake = {
						name = "Mooncakes",
						module = "moonbit.mooncakes.completion.blink",
						enabled = function()
							local name = vim.fn.expand("%:t")
							return name == "moon.mod.json" or name == "moon.pkg"
						end,
						opts = { max_items = 100 },
					},
					dadbod = {
						name = "Dadbod",
						module = "vim_dadbod_completion.blink",
					},
				},
			},

			-- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
			-- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
			-- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
			--
			-- See the fuzzy documentation for more information
			fuzzy = { implementation = "prefer_rust_with_warning" },
		},
			opts_extend = { "sources.default" },
	},
	{
		"pmizio/typescript-tools.nvim",
		ft = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
		dependencies = { "nvim-lua/plenary.nvim", "neovim/nvim-lspconfig" },
		opts = {
			settings = {
				expose_as_code_action = "all",
				complete_function_calls = true,
			},
		},
		keys = {
			{ "<leader>co", "<cmd>TSToolsOrganizeImports<cr>", desc = "Organize Imports" },
			{ "<leader>cI", "<cmd>TSToolsAddMissingImports<cr>", desc = "Add Missing Imports" },
			{ "<leader>cX", "<cmd>TSToolsFixAll<cr>", desc = "TypeScript Fix All" },
			{ "<leader>cR", "<cmd>TSToolsRenameFile<cr>", desc = "Rename TypeScript File" },
		},
	},
	{
		"mrcjkb/rustaceanvim",
		version = "^6",
		lazy = false,
		init = function()
			vim.g.rustaceanvim = {
				server = {
					default_settings = {
						["rust-analyzer"] = {
							checkOnSave = {
								command = "clippy",
								extraArgs = {
									"--",
									"-W", "clippy::pedantic",
									"-W", "clippy::nursery",
									"-A", "clippy::module_name_repetitions",
									"-A", "clippy::must_use_candidate",
								},
							},
							diagnostics = {
								enable = true,
								styleLints = { enable = true },
							},
							procMacro = { enable = true },
							cargo = { features = {} },
							inlayHints = {
								bindingModeHints = { enable = true },
								closureReturnTypeHints = { enable = "with_block" },
								lifetimeElisionHints = { enable = "always" },
							},
						},
					},
				},
			}
		end,
	},
	{
		"p00f/clangd_extensions.nvim",
		ft = { "c", "cpp", "objc", "objcpp", "cuda", "proto" },
		opts = {
			inlay_hints = { inline = true },
			ast = {
				role_icons = {
					type = "🄣",
					declaration = "🄓",
					expression = "🄔",
					statement = ";",
					specifier = "🄢",
					["template argument"] = "🆃",
				},
			},
		},
	},
	{
		"ray-x/go.nvim",
		ft = { "go", "gomod" },
		dependencies = {
			"ray-x/guihua.lua",
			"neovim/nvim-lspconfig",
			"nvim-treesitter/nvim-treesitter",
		},
		opts = {
			lsp_inlay_hints = { enable = true },
		},
		keys = {
			{ "<leader>cgt", "<cmd>GoTest<cr>", ft = "go", desc = "Go Test" },
			{ "<leader>cgf", "<cmd>GoTestFunc<cr>", ft = "go", desc = "Go Test Func" },
			{ "<leader>cge", "<cmd>GoIfErr<cr>", ft = "go", desc = "Go If Err" },
			{ "<leader>cgb", "<cmd>GoBuild %:h<cr>", ft = "go", desc = "Go Build Package" },
			{ "<leader>cgr", "<cmd>GoRun<cr>", ft = "go", desc = "Go Run Package" },
			{ "<leader>cgd", "<cmd>GoDebug<cr>", ft = "go", desc = "Go Debug" },
			{ "<leader>cgc", "<cmd>GoCoverage<cr>", ft = "go", desc = "Go Coverage" },
			{ "<leader>cga", "<cmd>GoAddTag json<cr>", ft = "go", desc = "Go Add Tags" },
			{ "<leader>cgR", "<cmd>GoRmTag json<cr>", ft = "go", desc = "Go Remove Tags" },
		},
	},
	{
		"stevearc/aerial.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-mini/mini.icons" },
		opts = {
			layout = {
				max_width = { 40, 0.25 },
				min_width = 16,
				resize_to_content = true,
			},
		},
		keys = {
			{ "<F12>", "<cmd>AerialToggle!<cr>", desc = "Toggle Outline" },
		},
	},
	{
		"Civitasv/cmake-tools.nvim",
		ft = { "c", "cpp", "cmake" },
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			require("cmake-tools").setup({
				cmake_command = "cmake",
				cmake_regenerate_on_save = false,
				cmake_generate_options = { "-GNinja", "-DCMAKE_EXPORT_COMPILE_COMMANDS=1" },
				cmake_build_directory = "build",
				cmake_compile_commands_from_lsp = true,
				cmake_virtual_text_support = false,
			})
		end,
		keys = {
			{ "<F5>", "<cmd>wa<cr><cmd>CMakeRun<cr>", desc = "CMake Run" },
			{ "<leader>cmb", "<cmd>wa<cr><cmd>CMakeBuild<cr>", desc = "CMake Build" },
			{ "<leader>cmc", "<cmd>wa<cr><cmd>CMakeGenerate<cr>", desc = "CMake Generate" },
			{ "<leader>cms", "<cmd>CMakeStopRunner<cr><cmd>CMakeStopExecutor<cr>", desc = "CMake Stop" },
			{ "<leader>cmv", "<cmd>CMakeSelectBuildType<cr>", desc = "CMake Build Type" },
			{ "<leader>cmr", "<cmd>wa<cr><cmd>CMakeRun<cr>", desc = "CMake Run" },
			{ "<leader>cmT", "<cmd>CMakeRunTest<cr>", desc = "CMake Run Tests" },
			{ "<leader>cmd", "<cmd>CMakeDebug<cr>", desc = "CMake Debug" },
			{ "<leader>cmt", "<cmd>CMakeSelectBuildTarget<cr>", desc = "CMake Select Target" },
		},
	},
	{
		"Mythos-404/xmake.nvim",
		version = "^3",
		lazy = true,
		dependencies = { "mfussenegger/nvim-dap" },
		opts = {
			on_save = {
				reload_project_info = true,
				lsp_compile_commands = {
					enable = true,
					output_dir = ".",
				},
			},
			debuger = {
				dap = {
					name = "Xmake Debug",
					type = "codelldb",
					request = "launch",
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
				},
			},
			runner = {
				type = "terminal",
				config = {
					terminal = {
						name = "Xmake Runner",
						prefix_name = "[Xmake]: ",
						split_size = 15,
						split_direction = "horizontal",
						focus = true,
						focus_auto_insert = true,
						auto_resize = true,
						close_on_success = false,
					},
				},
			},
			execute = {
				type = "quickfix",
				config = {
					quickfix = {
						show = "only_on_error",
						size = 15,
						position = "botright",
						close_on_success = true,
					},
				},
			},
		},
		config = function(_, opts)
			require("xmake").setup(opts)
		end,
		keys = {
			{ "<leader>xr", "<cmd>Xmake run @<cr>", desc = "Xmake Run" },
			{ "<leader>xb", "<cmd>Xmake build @<cr>", desc = "Xmake Build" },
			{ "<leader>xd", "<cmd>Xmake debug @<cr>", desc = "Xmake Debug" },
			{ "<leader>xc", "<cmd>Xmake clean @<cr>", desc = "Xmake Clean" },
			{ "<leader>xm", function()
				local info = require("xmake.info")
				info.mode.load()
				vim.ui.select(info.mode.list, { prompt = "Select Xmake mode:" }, function(choice)
					if choice then vim.cmd.Xmake({ "mode", choice }) end
				end)
			end, desc = "Xmake Set Mode" },
			{ "<leader>xt", function()
				local targets = vim.fn.systemlist("xmake show -l targets 2>/dev/null")
				if #targets == 0 then
					vim.notify("No xmake targets found", vim.log.levels.WARN)
					return
				end
				vim.ui.select(targets, { prompt = "Select Target:" }, function(choice)
					if choice then
						vim.cmd("Xmake run " .. choice)
					end
				end)
			end, desc = "Xmake Select & Run Target" },
			{ "<leader>xT", function()
				local info = require("xmake.info")
				info.toolchain.load()
				vim.ui.select(info.toolchain.list, { prompt = "Select Xmake toolchain:" }, function(choice)
					if choice then vim.cmd.Xmake({ "toolchain", choice }) end
				end)
			end, desc = "Xmake Set Toolchain" },
			{ "<leader>xa", function()
				local info = require("xmake.info")
				info.arch.load()
				vim.ui.select(info.arch.list, { prompt = "Select Xmake arch:" }, function(choice)
					if choice then vim.cmd.Xmake({ "arch", choice }) end
				end)
			end, desc = "Xmake Set Arch" },
		},
	},
}
