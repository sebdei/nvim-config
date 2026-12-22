-- luacheck: globals vim
return {
	-- Core debugging framework (nvim-dap).
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"nvim-neotest/nvim-nio", -- async support, required by nvim-dap-ui
			"rcarriga/nvim-dap-ui",
			{
				"williamboman/mason.nvim",
				opts = { ensure_installed = { "java-debug-adapter", "java-test" } },
			},
		},
		config = function()
			local dap = require("dap")

			-- Java has no standalone DAP server: the adapter is an extension of jdtls
			-- (java-debug). We ask jdtls to start a debug session; it answers with the
			-- port of the java-debug adapter, which in turn connects to the JDWP port
			-- given in the attach configuration below. This needs the
			-- java-debug-adapter bundle on jdtls (see lsp/jdtls.lua).
			dap.adapters.java = function(callback)
				vim.lsp.buf_request(0, "workspace/executeCommand", {
					command = "vscode.java.startDebugSession",
					arguments = {},
				}, function(err, result)
					if err then
						vim.notify("Java debug session failed: " .. vim.inspect(err), vim.log.levels.ERROR)
						return
					end
					if type(result) == "table" then
						result = result[1] -- some servers wrap the result
					end
					callback({ type = "server", host = "127.0.0.1", port = result })
				end)
			end

			-- LoyJoy scripts/dev.sh starts the Quarkus backends in dev mode with a
			-- debug agent per app (-Ddebug). These are the JDWP ports to attach to:
			--   manager :5005   runtime :5006   admin :5007
			-- (The 4567/4568/4579 ports are HTTP, not for debugging.)
			local loyjoy = {
				{ name = "Manager", port = 5005 },
				{ name = "Runtime", port = 5006 },
				{ name = "Admin", port = 5007 },
			}

			local function attach_loyjoy()
				local choices = vim.tbl_map(function(p)
					return { label = p.name .. " (:" .. p.port .. ")", value = p.port }
				end, loyjoy)
				vim.ui.select(choices, {
					prompt = "LoyJoy-Prozess zum Anhängen wählen",
					format_item = function(item)
						return item.label
					end,
				}, function(choice)
					if choice then
						dap.run({
							type = "java",
							request = "attach",
							name = "Attach " .. choice.label,
							hostName = "127.0.0.1",
							port = choice.value,
						})
					end
				end)
			end

			dap.configurations.java = vim.tbl_map(function(p)
				return {
					type = "java",
					request = "attach",
					name = "Attach LoyJoy " .. p.name .. " (:" .. p.port .. ")",
					hostName = "127.0.0.1",
					port = p.port,
				}
			end, loyjoy)

			-- Keymaps (F5/F10/F11/F12 always continue/step while a session runs)
			local map = function(mode, keys, fn, desc)
				vim.keymap.set(mode, keys, fn, { desc = desc })
			end
			map("n", "<F5>", function() dap.continue() end, "DAP [C]ontinue")
			map("n", "<F10>", function() dap.step_over() end, "DAP step [O]ver")
			map("n", "<F11>", function() dap.step_into() end, "DAP step [I]nto")
			map("n", "<F12>", function() dap.step_out() end, "DAP step [O]ut")
			map("n", "<leader>db", dap.toggle_breakpoint, "DAP toggle [B]reakpoint")
			map("n", "<leader>dB", function()
				dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
			end, "DAP [B]reakpoint with condition")
			map("n", "<leader>dc", function() dap.continue() end, "DAP [C]ontinue")
			map("n", "<leader>dr", function() dap.repl.toggle() end, "DAP [R]EPL")
			map("n", "<leader>dl", attach_loyjoy, "Attach [L]oyJoy process")
		end,
	},

	-- Debugging UI (breakpoints, scopes, watches).
	{
		"rcarriga/nvim-dap-ui",
		dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
		config = function()
			local dap, dapui = require("dap"), require("dapui")
			dapui.setup()

			-- Open the UI when a session starts; close it when it ends.
			local group = vim.api.nvim_create_augroup("dapui", { clear = true })
			vim.api.nvim_create_autocmd("User", {
				group = group,
				pattern = "Dap*",
				callback = function()
					if dap.session() then
						dapui.open()
					else
						dapui.close()
					end
				end,
			})

			local map = function(mode, keys, fn, desc)
				vim.keymap.set(mode, keys, fn, { desc = desc })
			end
			map("n", "<leader>du", dapui.toggle, "DAP [U]I toggle")
			map("n", "<leader>de", function() dapui.eval() end, "DAP [E]val expression")
		end,
	},
}
