return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		delay = 20,
		icons = { mappings = vim.g.have_nerd_font },
		preset = "modern",
		spec = {
			{ "g", group = "Goto", mode = { "n" } },
			{ "gr", group = "LSP", mode = { "n", "x" } },
			{ "ga", group = "C[a]lls", mode = { "n" } },
			{ "<leader>g", group = "Git", mode = { "n" } },
			{ "<leader>gw", group = "[W]orktree", mode = { "n" } },
			{ "<leader>f", group = "[F]ind", mode = { "n", "v" } },
			{ "<leader>c", group = "[C]ode", mode = { "n", "v" } },
			{ "<leader>s", group = "[S]hell", mode = { "n" } },
			{ "<leader>t", group = "[T]oggle" },
		},
	},
	keys = {
		{
			"<leader>?",
			function()
				require("which-key").show({ global = false })
			end,
			desc = "Buffer Local Keymaps (which-key)",
		},
	},
}
