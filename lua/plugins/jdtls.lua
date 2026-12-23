-- Java extras on top of vim.lsp.enable("jdtls"): opens library classes (jdt://),
-- extra refactorings, JUnit tests and the java debug adapter for nvim-dap.
-- Server settings live in after/lsp/jdtls.lua.
return {
	"mfussenegger/nvim-jdtls",
	lazy = false, -- must handle jdt:// buffers and LspAttach
	dependencies = { "mfussenegger/nvim-dap" },
	config = function()
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("jdtls-keymaps", { clear = true }),
			pattern = "java",
			callback = function(args)
				vim.keymap.set("n", "<leader>dn", function()
					require("jdtls").test_nearest_method()
				end, { buffer = args.buf, desc = "DAP test [N]earest method" })
				vim.keymap.set("n", "<leader>df", function()
					require("jdtls").test_class()
				end, { buffer = args.buf, desc = "DAP test class ([F]ile)" })
			end,
		})
	end,
}
