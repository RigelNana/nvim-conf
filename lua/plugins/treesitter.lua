return {
	{
		"nvim-treesitter/nvim-treesitter",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			local parsers = {
				"bash", "c", "cpp", "css", "go", "html", "javascript", "json", "lua",
				"markdown", "markdown_inline", "python", "query", "rust", "toml", "tsx", "typescript",
				"typst", "vim", "vimdoc", "yaml",
			}
			require("nvim-treesitter").install(parsers)
			vim.api.nvim_create_autocmd("FileType", {
				callback = function()
					pcall(vim.treesitter.start)
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		event = { "BufReadPost", "BufNewFile" },
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = { lookahead = true },
				move = { set_jumps = true },
			})

			local select = require("nvim-treesitter-textobjects.select")
			local select_maps = {
				["af"] = { "@function.outer", "outer function" },
				["if"] = { "@function.inner", "inner function" },
				["ac"] = { "@class.outer", "outer class" },
				["ic"] = { "@class.inner", "inner class" },
				["aa"] = { "@parameter.outer", "outer argument" },
				["ia"] = { "@parameter.inner", "inner argument" },
				["ai"] = { "@conditional.outer", "outer conditional" },
				["ii"] = { "@conditional.inner", "inner conditional" },
				["al"] = { "@loop.outer", "outer loop" },
				["il"] = { "@loop.inner", "inner loop" },
			}
			for lhs, spec in pairs(select_maps) do
				vim.keymap.set({ "x", "o" }, lhs, function()
					select.select_textobject(spec[1], "textobjects")
				end, { desc = "Select " .. spec[2] })
			end

			local move = require("nvim-treesitter-textobjects.move")
			local move_next = {
				["]f"] = { "@function.outer", "Next function" },
				["]c"] = { "@class.outer", "Next class" },
				["]a"] = { "@parameter.inner", "Next argument" },
			}
			for lhs, spec in pairs(move_next) do
				vim.keymap.set({ "n", "x", "o" }, lhs, function()
					move.goto_next_start(spec[1], "textobjects")
				end, { desc = spec[2] })
			end

			local move_prev = {
				["[f"] = { "@function.outer", "Prev function" },
				["[c"] = { "@class.outer", "Prev class" },
				["[a"] = { "@parameter.inner", "Prev argument" },
			}
			for lhs, spec in pairs(move_prev) do
				vim.keymap.set({ "n", "x", "o" }, lhs, function()
					move.goto_previous_start(spec[1], "textobjects")
				end, { desc = spec[2] })
			end

			local swap = require("nvim-treesitter-textobjects.swap")
			vim.keymap.set("n", "<leader>c>", function()
				swap.swap_next("@parameter.inner")
			end, { desc = "Swap next argument" })
			vim.keymap.set("n", "<leader>c<", function()
				swap.swap_previous("@parameter.inner")
			end, { desc = "Swap prev argument" })
		end,
	},
	{
		"windwp/nvim-ts-autotag",
		event = { "BufReadPost", "BufNewFile" },
		opts = {},
	},
}
