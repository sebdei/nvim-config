return {
	"WhoIsSethDaniel/mason-tool-installer.nvim",
	enabled = false,
	dependencies = { "mason.nvim" },
	opts = {
		ensure_installed = {
			"lua-language-server", -- lua_ls
			"gopls",
			"jdtls",
			"typescript-language-server", -- ts_ls
			"vue-language-server", -- vue_ls
			"stylua", -- conform
		},
		auto_update = true,
		run_on_start = true,
	},
}
