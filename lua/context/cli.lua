local M = {}
local config = require("context.config")

--- Runs the context CLI asynchronously
---@param args table List of arguments (e.g., {"src/", "-i", "sr"})
---@param on_success function Callback function receiving the stdout string
---@param on_error function Callback function receiving the stderr string
function M.run(args, on_success, on_error)
	local cmd = { config.options.executable }

	-- Append default arguments from config
	for _, v in ipairs(config.options.default_args) do
		table.insert(cmd, v)
	end

	-- Append user-provided arguments
	for _, v in ipairs(args) do
		table.insert(cmd, v)
	end

	-- Run asynchronously
	vim.system(cmd, { text = true }, function(out)
		if out.code == 0 and out.stdout and out.stdout ~= "" then
			on_success(out.stdout)
		else
			on_error(out.stderr or "Context CLI failed with exit code " .. tostring(out.code))
		end
	end)
end

return M
