-- The "*" trimmers count as formatters for every filetype, so "fallback" would never
-- reach the LSP. Run the LSP after trimming unless the filetype has its own formatter.
local function lsp_format_for(bufnr)
	local has_own_formatter = require("conform").formatters_by_ft[vim.bo[bufnr].filetype] ~= nil
	return has_own_formatter and "fallback" or "last"
end

return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	keys = {
		{
			"<leader>cf",
			function()
				require("conform").format({ async = true, lsp_format = lsp_format_for(0) })
			end,
			mode = "",
			desc = "Code [F]ormat buffer",
		},
	},
	opts = {
		notify_on_error = false,
		format_on_save = function(bufnr)
			-- Disable "format_on_save lsp_fallback" for languages that don't
			-- have a well standardized coding style. You can add additional
			-- languages here or re-enable it for the disabled ones.
			local disable_filetypes = { c = true, cpp = true, javascript = true, vue = true }
			if disable_filetypes[vim.bo[bufnr].filetype] then
				return nil
			else
				return {
					timeout_ms = 1500,
					lsp_format = lsp_format_for(bufnr),
				}
			end
		end,
		formatters_by_ft = {
			-- Apply trimming on save for every filetype (replaces the old manual BufWritePre autocmd)
			["*"] = { "trim_whitespace", "trim_newlines" },
			lua = { "stylua" },
			-- Conform can also run multiple formatters sequentially
			-- python = { "isort", "black" },
			--
			-- You can use 'stop_after_first' to run the first available formatter from the list
			javascript = { "prettierd", "prettier", stop_after_first = true },
		},
	},
}
