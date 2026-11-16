return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		delay = 20,
		icons = { mappings = vim.g.have_nerd_font },
		preset = "modern",
		spec = {
			{ "g", group = "Goto / LSP", mode = { "n" } },
			{ "<leader>g", group = "Git", mode = { "n" } },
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
