return {
	"sindrets/diffview.nvim",
	cmd = {
		"DiffviewOpen",
		"DiffviewFileHistory",
		"DiffviewClose",
		"DiffviewRefresh",
	},

	---@module "diffview"
	---@type diffview.config
	opts = {
		-- Keep the defaults; extend as needed later
		view = {
			default_layout = "diff2_horizontal",
		},
	},

	keys = {
		-- Diff of working tree vs HEAD
		{
			"<leader>gd",
			":DiffviewOpen<CR>",
			desc = "[G]it [D]iff (worktree vs HEAD)",
		},
		-- Your main use case: compare current branch against a base, default main
		{
			"<leader>gv",
			function()
				local base = vim.fn.input({ prompt = "Compare against base: ", default = "main" })
				base = base == "" and "main" or base
				vim.cmd("DiffviewOpen " .. base .. "...HEAD")
			end,
			desc = "[G]it diff [V]s base branch (default: main)",
		},
		-- Shortcut straight to main
		{
			"<leader>gM",
			":DiffviewOpen main...HEAD<CR>",
			desc = "[G]it diff vs [M]ain",
		},
		-- File history of the current buffer
		{
			"<leader>gh",
			":DiffviewFileHistory %<CR>",
			desc = "[G]it file [H]istory",
		},
		-- Repo-wide history
		{
			"<leader>gH",
			":DiffviewFileHistory<CR>",
			desc = "[G]it [H]istory (all files)",
		},
		-- Close the diff view
		{
			"<leader>gc",
			":DiffviewClose<CR>",
			desc = "[G]it diff [C]lose",
		},
		-- Refresh after external git changes (e.g. after rebase)
		{
			"<leader>gr",
			":DiffviewRefresh<CR>",
			desc = "[G]it diff [R]efresh",
		},
	},
}
