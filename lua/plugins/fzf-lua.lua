local function get_dir_of_buffer()
	local bufferDir = vim.fn.expand("%:p:h")

	if bufferDir == "" or vim.bo.buftype ~= "" then
		-- fallback for unnamed/terminal/oil-style buffers
		return vim.uv.cwd()
	else
		return bufferDir
	end
end

return {
	"ibhagwan/fzf-lua",

	-- optional for icon support
	-- dependencies = { "nvim-tree/nvim-web-devicons" },
	-- or if using mini.icons/mini.nvim
	dependencies = { "nvim-mini/mini.icons" },

	---@module "fzf-lua"
	keys = {
		{ "<leader><leader>", ":FzfLua buffers<CR>", desc = "[F]ind in Buffers" },
		{ "<leader>f.", ":FzfLua resume<CR>", desc = "[F]ind resume[.]" },
		{ "<leader>f/", ":FzfLua grep_curbuf<CR>", desc = "[F]ind in current buffer" },

		{ "<leader>fC", ":FzfLua git_commits<CR>", desc = "[F]ind [C]ommits" },
		{ "<leader>fD", ":FzfLua diagnostics_document<CR>", desc = "[F]ind [d]iagnostics" },
		{ "<leader>fW", ":FzfLua grep_cWORD<CR>", desc = "[F]ind [W]ORD" },

		{ "<leader>fb", ":FzfLua git_bcommits<CR>", desc = "[F]ind [b]uffer commits" },
		{ "<leader>fc", ":FzfLua commands<CR>", desc = "[F]ind [c]ommands" },
		{
			"<leader>fdf",
			function()
				require("fzf-lua").files({ cwd = get_dir_of_buffer(), cwd_prompt = true })
			end,
			desc = "[F]ind in buffers [d]ir [f]iles",
		},
		{
			"<leader>fdg",
			function()
				require("fzf-lua").live_grep({ cwd = get_dir_of_buffer() })
			end,
			desc = "[F]ind in buffer [d]ir [g]rep",
		},
		{ "<leader>ff", ":FzfLua files<CR>", desc = "[F]ind [F]iles" },
		{ "<leader>fg", ":FzfLua live_grep<CR>", desc = "[F]ind [g]rep" },
		{ "<leader>fh", ":FzfLua helptags<CR>", desc = "[F]ind [h]elp" },
		{ "<leader>fk", ":FzfLua keymaps<CR>", desc = "[F]ind [k]eymaps" },
		{ "<leader>fo", ":FzfLua oldfiles<CR>", desc = "[F]ind [o]ld Files" },
		{ "<leader>fq", ":FzfLua quickfix<CR>", desc = "[F]ind [q]uickfix" },
		{ "<leader>fr", ":FzfLua registers<CR>", desc = "[F]ind [r]egisters" },
		{ "<leader>fw", ":FzfLua grep_cword<CR>", desc = "[F]ind [w]ord" },
		{ "<leader>fz", ":FzfLua<CR>", desc = "[F][z]f" },
		{
			"<leader>fn",
			function()
				require("fzf-lua").files({
					cwd = vim.fn.stdpath("config"),
					prompt = "Config> ",
				})
			end,
			desc = "[F]ind [N]eovim config",
		},
		{
			"<leader>ft",
			function()
				require("fzf-lua").files({ fzf_opts = { ["--query"] = vim.fn.expand("<cword>") } })
			end,
			desc = "[F]ind file and Go[T]o",
		},
	},
	config = function()
		local fzf = require("fzf-lua")

		fzf.setup({
			defaults = { formatter = "path.filename_first" },
		})

		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("fzf-lua-lsp-attach", { clear = true }),
			callback = function(event)
				local set_keymap = function(keys, func, desc, mode)
					mode = mode or "n"
					vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = desc })
				end

				set_keymap("gr", fzf.lsp_references, "Goto [R]eferences")
				set_keymap("gI", fzf.lsp_implementations, "Goto [I]mplementation")
				set_keymap("gd", fzf.lsp_definitions, "Goto [D]efinition")
				set_keymap("gO", fzf.lsp_document_symbols, "Document [O]symbols")
				set_keymap("gW", fzf.lsp_live_workspace_symbols, "[W]orkspace Symbols")
				set_keymap("gy", fzf.lsp_typedefs, "Goto t[y]pe Definition")

				-- Hierarchies: call hierarchy is two-directional
				set_keymap("gai", fzf.lsp_incoming_calls, "C[a]lls (I)ncoming")
				set_keymap("gao", fzf.lsp_outgoing_calls, "C[a]lls (O)utgoing")
				set_keymap("gY", vim.lsp.buf.typehierarchy, "Type [Y]ierarchy (supertypes)")
			end,
		})
	end,
}
