local M = {}

function M.executable(name, extension, relative)
	local path = vim.fn.exepath(name)
	if path ~= "" then return path end
	local match = vim.fn.globpath(vim.fn.expand("~/.vscode-oss/extensions"), extension .. "/" .. relative, false, true)[1]
	return match or name
end

function M.extension(extension, relative)
	return vim.fn.globpath(vim.fn.expand("~/.vscode-oss/extensions"), extension .. "/" .. relative, false, true)[1]
end

return M
