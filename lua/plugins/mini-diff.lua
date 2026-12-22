return {
	"nvim-mini/mini.diff",
	enabled = true,
	version = false,
	-- Needs to be active to track and visualize diffs on entering a buffer
	lazy = false,
	---@type MiniDiff.config
	opts = {
		view = {
			-- Show signs in the sign column (gitsigns-style) instead of
			-- coloring line numbers
			style = "sign",
		},
	},
	config = function(_, opts)
		require("mini.diff").setup(opts)
	end,
	keys = {
		{
			"<leader>to",
			function()
				require("mini.diff").toggle_overlay()
			end,
			desc = "[T]oggle hunk [o]verlay",
		},
	},
}
