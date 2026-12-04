return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		-- Parser names installable by nvim-treesitter ("tsx" is a separate
		-- parser in the rewrite, needed for .tsx highlighting).
		local parsers = {
			"go",
			"java",
			"javascript",
			"typescript",
			"tsx",
			"html",
			"css",
			"json",
			"lua",
			"vue",
			"yaml",
			"markdown",
			"bash",
		}

		require("nvim-treesitter").setup()
		-- Install parsers + queries for the languages you use (no-op if installed)
		require("nvim-treesitter").install(parsers)

		-- Filetypes that get treesitter highlighting (features are not auto-enabled).
		-- "typescriptreact" is the .tsx filetype, mapped to the "typescript" parser.
		local highlighted_filetypes = {
			"go",
			"java",
			"javascript",
			"javascriptreact",
			"typescript",
			"typescriptreact",
			"html",
			"css",
			"json",
			"lua",
			"vue",
			"yaml",
			"markdown",
			"bash",
		}
		vim.api.nvim_create_autocmd("FileType", {
			pattern = table.concat(highlighted_filetypes, ","),
			callback = function(args)
				vim.treesitter.start(args.buf)
			end,
		})
	end,
}
