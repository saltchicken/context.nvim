local M = {}

M.defaults = {
	-- Default arguments to pass to the CLI on every run
	default_args = {},

	-- Whether to show vim.notify messages during execution
	notify = true,

	-- The name or path of the executable
	executable = "context",
}

M.options = {}

function M.setup(opts)
	M.options = vim.tbl_deep_extend("force", M.defaults, opts or {})
end

return M
