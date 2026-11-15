-- opencode.nvim: integration with the OpenCode v2 CLI.
-- `main` (default branch) supports OpenCode v2; tagged releases are v1-only.
-- Config is passed via `vim.g.opencode_opts` (optional, defaults are fine).
return {
	"nickjvandyke/opencode.nvim",
	enabled = true,
	event = "VeryLazy",
	keys = {
		{
			"<leader>cl",
			function()
				return require("opencode").operator("@this") .. "_"
			end,
			mode = "n",
			expr = true,
			desc = "Append line to OpenCode",
		},
		{
			"<leader>cn",
			function()
				vim.cmd("vsplit term://opencode")
			end,
			desc = "OpenCode [n]ew terminal",
		},
		{
			"<leader>co",
			'<Cmd>lua require("opencode").ask("@this: ")<CR>',
			mode = { "n", "x" },
			desc = "Ask OpenCode",
		},
		{
			"<leader>cr",
			function()
				return require("opencode").operator("@this")
			end,
			mode = { "n", "x" },
			expr = true,
			desc = "Append range to OpenCode",
		},
		{
			"<leader>cs",
			'<Cmd>lua require("opencode").ask("")<CR>',
			mode = { "n", "x" },
			desc = "Ask OpenCode",
		},
		{
			"<leader>cx",
			'<Cmd>lua require("opencode").select()<CR>',
			mode = { "n", "x" },
			desc = "Select OpenCode",
		},
	},
}
