return {
	{
		"moonbit-community/moonbit.nvim",
		ft = { "moonbit" },
		event = { "BufReadPre moon.mod.json", "BufReadPre moon.pkg" },
		opts = {
			mooncakes = {
				virtual_text = true,
				use_local = true,
			},
			treesitter = {
				enabled = true,
				auto_install = true,
			},
			lsp = {
				native = false,
				on_attach = function(client, bufnr) end,
				capabilities = vim.lsp.protocol.make_client_capabilities(),
			},
			jsonls = {
				settings = {},
			},
		},
	},
}
