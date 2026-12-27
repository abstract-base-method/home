return {
	{
		"nickjvandyke/opencode.nvim",
		dependencies = { { "folke/snacks.nvim", opts = { terminal = {} } } },
		config = function()
			local opencode = require("opencode")

			vim.g.opencode_opts = vim.g.opencode_opts or {}
			vim.o.autoread = true

			local map = vim.keymap.set
			local cmd = { "opencode" }

			-- OpenCode 2 handles prompts and commands in its own terminal.
			local function with_terminal(action)
				local term, created = Snacks.terminal.get(cmd)
				term:show():focus()
				if not created then
					action(term)
					return
				end

				vim.api.nvim_create_autocmd("User", {
					pattern = "OpencodeEvent:server.connected",
					once = true,
					callback = function()
						if term:valid() then
							action(term)
						end
					end,
				})
			end

			local function send(term, keys)
				vim.api.nvim_chan_send(vim.bo[term.buf].channel, vim.keycode(keys))
			end

			map({ "n", "x" }, "<C-a>", function()
				local path = vim.api.nvim_buf_get_name(0)
				local from, to = vim.fn.line("v"), vim.fn.line(".")
				with_terminal(function()
					if path ~= "" then
						opencode.mention(path, from, to)
					end
				end)
			end, { desc = "Ask opencode" })

			map({ "n", "x" }, "<C-x>", function()
				with_terminal(function(term)
					send(term, "<C-p>")
				end)
			end, { desc = "Execute opencode action…" })

			map({ "n", "t" }, "<C-.>", function()
				Snacks.terminal.toggle(cmd)
			end, { desc = "Toggle opencode" })

			map({ "n", "x" }, "go", function()
				return opencode.operator()
			end, { expr = true, desc = "Add range to opencode" })

			map("n", "goo", function()
				return opencode.operator() .. "_"
			end, { expr = true, desc = "Add line to opencode" })

			-- OpenCode binds half-page scrolling to Ctrl-Alt-U/D.
			local function scroll(keys)
				return function()
					local term = Snacks.terminal.get(cmd, { create = false })
					if term then
						send(term, keys)
					end
				end
			end

			map("n", "<S-C-u>", scroll("<Esc><C-u>"), { desc = "opencode half page up" })
			map("n", "<S-C-d>", scroll("<Esc><C-d>"), { desc = "opencode half page down" })

			map("n", "+", "<C-a>", { desc = "Increment", noremap = true })
			map("n", "-", "<C-x>", { desc = "Decrement", noremap = true })
		end,
	},
}
