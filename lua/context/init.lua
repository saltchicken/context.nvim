-- lua/context/init.lua
local M = {}
local config = require("context.config")
local cli = require("context.cli")

--- Setup the plugin and create user commands
function M.setup(opts)
	config.setup(opts)

	-- Command to gather context and copy it directly to the system clipboard
	vim.api.nvim_create_user_command("ContextCopy", function(args)
		if config.options.notify then
			vim.notify("Gathering codebase context...", vim.log.levels.INFO, { title = "context.nvim" })
		end

		cli.run(args.fargs, function(output)
			-- SCHEDULE everything that touches Neovim state back to the main thread
			vim.schedule(function()
				-- Copy to system clipboard ('+' register)
				vim.fn.setreg("+", output)

				if config.options.notify then
					vim.notify(
						"Context successfully copied to clipboard!",
						vim.log.levels.INFO,
						{ title = "context.nvim" }
					)
				end
			end)
		end, function(err)
			vim.schedule(function()
				vim.notify(err, vim.log.levels.ERROR, { title = "context.nvim" })
			end)
		end)
	end, {
		nargs = "*",
		complete = "file",
		desc = "Run context CLI and copy output to clipboard",
	})
end

--- Programmatic Lua API for other plugins to consume context
---@param args table List of CLI arguments
---@param callback function Function to run with the resulting text
function M.gather(args, callback)
	cli.run(args, callback, function(err)
		vim.schedule(function()
			vim.notify("API Error: " .. err, vim.log.levels.ERROR, { title = "context.nvim" })
		end)
	end)
end

return M
