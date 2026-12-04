return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		signs = {
			add = { text = "▎" },
			change = { text = "▎" },
			delete = { text = "" },
			topdelete = { text = "" },
			changedelete = { text = "▎" },
			untracked = { text = "▎" },
		},
		signcolumn = true,
		auto_attach = true,
	},
	keys = {
		{ "<leader>tg", "<cmd>Gitsigns toggle_signs<CR>", desc = "[T]oggle [G]itsigns signs" },
	},
}
