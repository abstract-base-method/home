return {
	{
		"neovim/nvim-lspconfig",
		opts = {
			servers = {
				vale_ls = {
					mason = false,
					filetypes = { "markdown", "text", "tex", "plaintex" },
					init_options = {
						installVale = false,
						syncOnStartup = false,
						configPath = vim.fn.stdpath("config") .. "/vale/vale.ini",
					},
				},
			},
		},
	},
}
