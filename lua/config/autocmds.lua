vim.api.nvim_create_autocmd({ "BufReadPost", "BufEnter" }, {
	group = vim.api.nvim_create_augroup("FixFiletypeDetection", { clear = true }),
	callback = function(args)
		if vim.bo[args.buf].filetype == "" then
			local path = vim.api.nvim_buf_get_name(args.buf)
			local ft = vim.filetype.match({ filename = path })
			if ft then
				vim.bo[args.buf].filetype = ft
			end
		end
	end,
})

vim.api.nvim_create_autocmd("BufEnter", {
	group = vim.api.nvim_create_augroup("ProjectRoot", { clear = true }),
	callback = function(args)
		if vim.bo[args.buf].buftype ~= "" then return end
		local manifest = vim.fs.find({
			"pixi.toml", "pixi.lock", "uv.toml", "uv.lock", "pyproject.toml",
			"justfile", "Justfile", ".justfile", "mise.toml", ".mise.toml", ".mise",
			"Cargo.toml", "go.work", "go.mod", "package.json", "setup.cfg",
			"requirements.txt", "xmake.lua", "CMakeLists.txt", "Makefile",
		}, { path = vim.api.nvim_buf_get_name(args.buf), upward = true })[1]
		local root = manifest and vim.fs.dirname(manifest) or vim.fs.root(args.buf, ".git")
		if not root and vim.tbl_contains({
			"rust", "python", "go", "javascript", "javascriptreact", "typescript", "typescriptreact", "c", "cpp",
			"sh", "bash", "zsh", "bats",
		}, vim.bo[args.buf].filetype) then
			root = vim.fs.dirname(vim.api.nvim_buf_get_name(args.buf))
		end
		if root and vim.fs.normalize(vim.fn.getcwd()) ~= vim.fs.normalize(root) then
			vim.cmd.tcd({ args = { root } })
		end
	end,
})

local shellcheck_ns = vim.api.nvim_create_namespace("shellcheck")
local shellcheck = require("config.tools").executable("shellcheck", "timonwong.shellcheck-*", "binaries/linux/x64/shellcheck")
local shellcheck_jobs = {}
local shellcheck_severity = {
	error = vim.diagnostic.severity.ERROR,
	warning = vim.diagnostic.severity.WARN,
	info = vim.diagnostic.severity.INFO,
	style = vim.diagnostic.severity.HINT,
}
local shellcheck_ft = { sh = true, bash = true, zsh = true, bats = true }

local function run_shellcheck(buf)
	if not vim.api.nvim_buf_is_valid(buf) or not shellcheck_ft[vim.bo[buf].filetype] then return end
	if shellcheck_jobs[buf] then shellcheck_jobs[buf]:kill(15) end
	local changedtick = vim.b[buf].changedtick
	local dialect = ({ bash = "bash", zsh = "bash", bats = "bash", sh = "sh" })[vim.bo[buf].filetype] or "bash"
	shellcheck_jobs[buf] = vim.system({ shellcheck, "--shell=" .. dialect, "--format=json1", "-" }, {
		stdin = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n"),
		text = true,
	}, vim.schedule_wrap(function(result)
		shellcheck_jobs[buf] = nil
		if not vim.api.nvim_buf_is_valid(buf) then return end
		if vim.b[buf].changedtick ~= changedtick then return end
		local ok, output = pcall(vim.json.decode, result.stdout or "")
		local diagnostics = {}
		for _, item in ipairs(ok and output.comments or {}) do
			diagnostics[#diagnostics + 1] = {
				lnum = item.line - 1,
				col = item.column - 1,
				end_lnum = item.endLine - 1,
				end_col = item.endColumn - 1,
				severity = shellcheck_severity[item.level],
				message = item.message,
				code = "SC" .. item.code,
				source = "shellcheck",
			}
		end
		vim.diagnostic.set(shellcheck_ns, buf, diagnostics)
	end))
end

vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave", "FileType" }, {
	group = vim.api.nvim_create_augroup("ShellCheck", { clear = true }),
	callback = function(args)
		if args.event == "FileType" then
			if shellcheck_ft[args.match] then run_shellcheck(args.buf) end
			return
		end
		run_shellcheck(args.buf)
	end,
})

-- Yank 高亮闪烁
vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("YankHighlight", { clear = true }),
	callback = function()
		vim.hl.on_yank({ timeout = 200 })
	end,
})

-- 自动检测外部修改
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
	group = vim.api.nvim_create_augroup("Checktime", { clear = true }),
	callback = function()
		if vim.o.buftype ~= "nofile" then
			vim.cmd("checktime")
		end
	end,
})

-- 去掉新行自动注释
vim.api.nvim_create_autocmd("BufEnter", {
	group = vim.api.nvim_create_augroup("DisableAutoComment", { clear = true }),
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
})



-- Filetype recognition: C++ modules + shell dialects
vim.filetype.add({
	extension = {
		cppm = "cpp",
		ixx = "cpp",
		bats = "bats",
		bash = "bash",
	},
	pattern = {
		[".*/%.bashrc"] = "bash",
		[".*/%.bash_profile"] = "bash",
		[".*/%.bash_aliases"] = "bash",
		[".*/%.zshrc"] = "zsh",
		[".*/%.zprofile"] = "zsh",
	},
})
