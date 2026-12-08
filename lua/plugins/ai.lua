return {
	{
		"folke/sidekick.nvim",
		event = "VeryLazy",
		opts = {
			nes = { enabled = false },
			copilot = { status = { enabled = false } },
			cli = {
				picker = "snacks",
				mux = {
					backend = "tmux",
					enabled = false,
				},
				tools = {
					omp = {
						cmd = { "omp" },
						is_proc = "\\<omp\\>",
						url = "https://github.com/can1357/oh-my-pi",
						resume = { "--resume" },
						continue = { "--continue" },
						native_scroll = false,
					},
				},
			},
		},
		keys = {
			{
				"<c-.>",
				function()
					require("sidekick.cli").toggle({ name = "omp", focus = true })
				end,
				desc = "Sidekick Toggle OMP",
				mode = { "n", "t", "i", "x" },
			},
			{
				"<leader>aa",
				function()
					require("sidekick.cli").toggle({ name = "omp", focus = true })
				end,
				desc = "Toggle OMP",
			},
			{
				"<leader>as",
				function()
					require("sidekick.cli").select({ filter = { installed = true } })
				end,
				desc = "Select AI CLI (omp/opencode/codex)",
			},
			{
				"<leader>ad",
				function()
					require("sidekick.cli").close()
				end,
				desc = "Detach AI Session",
			},
			{
				"<leader>at",
				function()
					require("sidekick.cli").send({ name = "omp", msg = "{this}" })
				end,
				mode = { "x", "n" },
				desc = "Send This to OMP",
			},
			{
				"<leader>af",
				function()
					require("sidekick.cli").send({ name = "omp", msg = "{file}" })
				end,
				desc = "Send File to OMP",
			},
			{
				"<leader>av",
				function()
					require("sidekick.cli").send({ name = "omp", msg = "{selection}" })
				end,
				mode = { "x" },
				desc = "Send Selection to OMP",
			},
			{
				"<leader>ap",
				function()
					require("sidekick.cli").prompt()
				end,
				mode = { "n", "x" },
				desc = "AI Prompt Picker",
			},
		},
	},
}
