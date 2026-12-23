return {
	"WhoIsSethDaniel/mason-tool-installer.nvim",
	dependencies = { "mason-org/mason.nvim" },
	opts = {
		ensure_installed = {
			-- jdtls comes from Homebrew (the Mason download is a dead link, Dec 2026):
			--   brew install --ignore-dependencies jdtls   (uses $JAVA_HOME)
			"java-debug-adapter", -- jdtls bundle for nvim-dap
			"java-test", -- jdtls bundle for running JUnit tests
			"lua-language-server", -- lua_ls
			"gopls",
			"vtsls",
			"vue-language-server", -- vue_ls
			"stylua", -- conform
			"prettierd", -- conform
		},
		auto_update = true,
		run_on_start = true,
	},
}
