local M = {}

local SHELL_FT = { sh = true, bash = true, zsh = true, bats = true }

function M.is_shell_ft(ft)
	return SHELL_FT[ft or vim.bo.filetype] == true
end

local function notify_missing(bin)
	vim.notify(bin .. " not found in PATH", vim.log.levels.WARN)
end

local function ensure(bin)
	if vim.fn.executable(bin) ~= 1 then
		notify_missing(bin)
		return false
	end
	return true
end

local function open_scratch(title, lines, filetype)
	vim.cmd("botright new")
	vim.api.nvim_win_set_height(0, math.min(20, math.max(8, #lines + 2)))
	local buf = vim.api.nvim_get_current_buf()
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].buftype = "nofile"
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].buflisted = false
	vim.bo[buf].modifiable = false
	vim.bo[buf].filetype = filetype or "text"
	vim.api.nvim_buf_set_name(buf, title)
	vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
	return buf
end

local function prompt(title, default, on_confirm)
	vim.ui.input({ prompt = title, default = default or "" }, function(value)
		if value and value:match("%S") then
			on_confirm(value)
		end
	end)
end

--- Filter buffer or visual selection through an external command (`:%!cmd` / `:'<,'>!cmd`).
function M.filter(cmd)
	local l1, l2
	local mode = vim.fn.mode()
	if mode:match("[vV\22]") then
		l1, l2 = vim.fn.line("v"), vim.fn.line(".")
		if l1 > l2 then
			l1, l2 = l2, l1
		end
	end
	local run = function(command)
		if l1 then
			vim.cmd(string.format("%d,%d!%s", l1, l2, command))
		else
			vim.cmd("%!" .. command)
		end
	end
	if cmd and cmd ~= "" then
		run(cmd)
		return
	end
	prompt("Filter through: ", nil, run)
end

--- Read command output below the cursor (`:r !cmd`).
function M.read(cmd)
	local run = function(command)
		vim.cmd("r !" .. command)
	end
	if cmd and cmd ~= "" then
		run(cmd)
		return
	end
	prompt("Read command: ", nil, run)
end

local function cword_or_prompt(label, cb)
	local word = vim.fn.expand("<cword>")
	if word ~= "" then
		prompt(label, word, cb)
	else
		prompt(label, nil, cb)
	end
end

--- Prefer tealdeer (`tldr`); fall back to offline bash help when unavailable.
function M.tldr(topic)
	local show = function(name)
		if vim.fn.executable("tldr") == 1 then
			Snacks.terminal.open({ "tldr", name }, { win = { position = "float" } })
			return
		end
		notify_missing("tldr (tealdeer)")
	end
	if topic and topic ~= "" then
		show(topic)
		return
	end
	cword_or_prompt("tldr: ", show)
end

--- Fetch a cheat.sh page into a scratch buffer.
function M.cheat(topic)
	local show = function(name)
		local query = name:gsub("%s+", "+")
		vim.notify("cheat.sh/" .. query .. " …", vim.log.levels.INFO)
		vim.system({ "curl", "-s", "https://cheat.sh/" .. query .. "?T" }, { text = true }, vim.schedule_wrap(function(result)
			if result.code ~= 0 or not result.stdout or result.stdout == "" then
				vim.notify("cheat.sh request failed", vim.log.levels.ERROR)
				return
			end
			open_scratch("cheat.sh/" .. query, vim.split(result.stdout, "\n", { plain = true }), "markdown")
		end))
	end
	if topic and topic ~= "" then
		show(topic)
		return
	end
	cword_or_prompt("cheat.sh: ", show)
end

--- Show `help` builtin documentation for a bash keyword/builtin.
function M.bash_help(topic)
	local show = function(name)
		local result = vim.system({ "bash", "-c", "help " .. vim.fn.shellescape(name) }, { text = true }):wait()
		local text = (result.stdout ~= "" and result.stdout) or result.stderr or ""
		if text == "" then
			vim.notify("No bash help for: " .. name, vim.log.levels.WARN)
			return
		end
		open_scratch("bash help: " .. name, vim.split(text, "\n", { plain = true }), "help")
	end
	if topic and topic ~= "" then
		show(topic)
		return
	end
	cword_or_prompt("bash help: ", show)
end

--- Run current buffer/file with bash (or bats for *.bats).
function M.run_file()
	local file = vim.fn.expand("%:p")
	if file == "" then
		vim.notify("No file to run", vim.log.levels.WARN)
		return
	end
	local ft = vim.bo.filetype
	if ft == "bats" or file:match("%.bats$") then
		if not ensure("bats") then return end
		Snacks.terminal.open({ "bats", file }, { cwd = vim.fn.getcwd() })
		return
	end
	Snacks.terminal.open({ "bash", file }, { cwd = vim.fn.getcwd() })
end

local function watch_prompt(bin, template)
	if not ensure(bin) then return end
	local file = vim.fn.expand("%:p")
	local default = template:gsub("{file}", file ~= "" and vim.fn.fnameescape(file) or ".")
	prompt(bin .. ": ", default, function(command)
		Snacks.terminal.open({ "bash", "-lc", command }, { cwd = vim.fn.getcwd() })
	end)
end

--- entr: rerun a command when files change.
function M.entr()
	local file = vim.fn.expand("%:p")
	local target = file ~= "" and vim.fn.fnameescape(file) or "."
	watch_prompt("entr", "ls " .. target .. " | entr -c bash " .. target)
end

--- watchexec: cross-platform file watcher.
function M.watchexec()
	local file = vim.fn.expand("%:p")
	local target = file ~= "" and vim.fn.fnameescape(file) or "."
	watch_prompt("watchexec", "watchexec -c -r -w " .. target .. " -- bash " .. target)
end

--- viddy: modern watch(1) with diff highlighting.
function M.viddy()
	local file = vim.fn.expand("%:p")
	local default = file ~= "" and ("viddy -d -n 1 -- bash " .. vim.fn.fnameescape(file)) or "viddy -d -n 1 -- "
	watch_prompt("viddy", default)
end

return M
