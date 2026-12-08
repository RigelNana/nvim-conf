local map = vim.keymap.set

-- 保存与关闭当前文件
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
map("n", "<leader>Q", "<cmd>confirm qa<cr>", { desc = "Quit Neovim" })

-- 视觉模式下缩进不退出选中 (神技)
map("v", "<", "<gv")
map("v", ">", ">gv")

-- 搜索后按 Esc 清除高亮
map({ "i", "n" }, "<esc>", "<cmd>noh<cr><esc>", { desc = "Escape and Clear hlsearch" })

--
-- 窗口跳转 (Ctrl + hjkl)
map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window" })
map("n", "-", "<CMD>Oil<CR>", { desc = "Open Parent Directory" })
map("n", "<leader>e", function()
	Snacks.explorer()
end, { desc = "File Explorer" })
map("n", "H", "<cmd>BufferLineCyclePrev<cr>", { desc = "Prev Buffer" })
map("n", "L", "<cmd>BufferLineCycleNext<cr>", { desc = "Next Buffer" })
map("n", "<leader>,", function()
	Snacks.picker.buffers()
end, { desc = "Buffers" })
map("n", "<leader>bb", "<cmd>buffer #<cr>", { desc = "Other Buffer" })
map("n", "<leader>bc", function()
	Snacks.bufdelete()
end, { desc = "Close Buffer" })
map("n", "<leader>bo", function()
	Snacks.bufdelete.other()
end, { desc = "Close Other Buffers" })
map("n", "<leader>bi", function()
	Snacks.bufdelete.invisible()
end, { desc = "Close Invisible Buffers" })

map("n", "<leader>ff", function()
	Snacks.picker.files()
end, { desc = "Find Files" })
-- 全局搜索文本 (Grep)
map("n", "<leader>fw", function()
	Snacks.picker.grep()
end, { desc = "Grep Text" })
-- 最近文件
map("n", "<leader>fr", function()
	Snacks.picker.recent()
end, { desc = "Recent Files" })
-- 最近项目
map("n", "<leader>fp", function()
	Snacks.picker.projects()
end, { desc = "Projects" })
map("n", "<leader>ps", function()
	require("persistence").save()
end, { desc = "Save Session" })
map("n", "<leader>pr", function()
	require("persistence").load()
end, { desc = "Restore Session" })
map("n", "<leader>pR", function()
	require("persistence").select()
end, { desc = "Select Session" })
-- 查找当前文件的符号 (函数、变量)
map("n", "<leader>fs", function()
	Snacks.picker.lsp_symbols()
end, { desc = "LSP Symbols" })
map("n", "<leader>sS", function()
	Snacks.picker.lsp_workspace_symbols()
end, { desc = "Workspace Symbols" })
map("n", "<leader>sh", function()
	Snacks.picker.help()
end, { desc = "Help Pages" })
map("n", "<leader>sk", function()
	Snacks.picker.keymaps()
end, { desc = "Keymaps" })
map("n", "<leader>sc", function()
	Snacks.picker.commands()
end, { desc = "Commands" })
map("n", "<leader>sr", function()
	Snacks.picker.resume()
end, { desc = "Resume Picker" })
map("n", "<leader>sd", function()
	Snacks.picker.diagnostics()
end, { desc = "Diagnostics (Workspace)" })
map("n", "<leader>sD", function()
	Snacks.picker.diagnostics_buffer()
end, { desc = "Diagnostics (Buffer)" })
map("n", "<leader>su", function()
	Snacks.picker.undo()
end, { desc = "Undo History" })
map("n", "<leader>gg", function()
	Snacks.lazygit()
end, { desc = "Lazygit" })
map("n", "<leader>gS", function()
	Snacks.picker.git_status()
end, { desc = "Git Status" })
map("n", "<leader>gl", function()
	Snacks.picker.git_log()
end, { desc = "Git Log" })

-- Git operations. Destructive history edits stay in Lazygit, where they are reviewable.
map("n", "<leader>gB", function() Snacks.picker.git_branches() end, { desc = "Git Branches" })
map("n", "<leader>gf", function() Snacks.picker.git_log_file() end, { desc = "File History" })
map("n", "<leader>gL", function() Snacks.picker.git_log_line() end, { desc = "Line History" })
map("n", "<leader>gH", function() Snacks.picker.git_diff() end, { desc = "Diff Hunks" })
map("n", "<leader>gz", function() Snacks.picker.git_stash() end, { desc = "Git Stash" })
map({ "n", "x" }, "<leader>go", function() Snacks.gitbrowse() end, { desc = "Git Open in Browser" })
map("n", "<leader>gP", function() Snacks.terminal.open({ "git", "push" }, { cwd = vim.fn.getcwd() }) end, { desc = "Git Push" })
map("n", "<leader>gF", function() Snacks.terminal.open({ "git", "fetch", "--all", "--prune" }, { cwd = vim.fn.getcwd() }) end, { desc = "Git Fetch All" })
map("n", "<leader>gU", function() Snacks.terminal.open({ "git", "pull", "--ff-only" }, { cwd = vim.fn.getcwd() }) end, { desc = "Git Pull FF Only" })
-- 诊断跳转
map("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Prev Diagnostic" })
map("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next Diagnostic" })

-- 配合 Snacks.picker 查看引用和定义
map("n", "gd", function()
	Snacks.picker.lsp_definitions()
end, { desc = "Goto Definition" })
map("n", "gr", function()
	Snacks.picker.lsp_references()
end, { desc = "References", nowait = true })
map("n", "gi", function()
	Snacks.picker.lsp_implementations()
end, { desc = "Goto Implementation" })
map("n", "gy", function()
	Snacks.picker.lsp_type_definitions()
end, { desc = "Goto Type Definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Goto Declaration" })
map("n", "gK", vim.lsp.buf.signature_help, { desc = "Signature Help" })

-- 重命名 (使用你刚选的 Snacks 或 Inc-Rename)
map("n", "<leader>rn", function()
	return ":IncRename " .. vim.fn.expand("<cword>")
end, { expr = true, desc = "Rename" })

-- 代码操作 (Code Action)
map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action" })

-- Snacks Terminal (浮窗终端)
map("n", "<leader>fT", function()
	Snacks.terminal.toggle()
end, { desc = "Toggle Terminal" })

-- Task runner: discovers npm/bun scripts, Cargo, Make and .vscode/tasks.json.
map("n", "<leader>oo", "<cmd>OverseerRun<cr>", { desc = "Run Task" })
map("n", "<leader>ol", "<cmd>OverseerRestartLast<cr>", { desc = "Restart Last Task" })
map("n", "<leader>ot", "<cmd>OverseerToggle bottom<cr>", { desc = "Task List" })
map("n", "<leader>oa", "<cmd>OverseerTaskAction<cr>", { desc = "Task Action" })
map("n", "<leader>os", "<cmd>OverseerShell<cr>", { desc = "Shell Task" })
map("n", "<leader>or", "<cmd>OverseerRun RUN<cr>", { desc = "Run Project" })
map("n", "<leader>ob", "<cmd>OverseerRun BUILD<cr>", { desc = "Build Project" })
map("n", "<leader>op", "<cmd>OverseerRun TEST<cr>", { desc = "Test Project" })
map("n", "<leader>oc", "<cmd>OverseerRun CLEAN<cr>", { desc = "Clean Project" })
map("n", "<leader>ov", function()
	require("overseer").run_task({ name = "TypeScript: Vite Dev" }, function(_, err)
		if err then vim.notify(err, vim.log.levels.ERROR) end
	end)
end, { desc = "Start Vite Dev" })
map("n", "<leader>oT", function()
	local task = require("overseer").list_tasks({ recent_first = true })[1]
	if task then task:open_output("horizontal") else vim.notify("No task output", vim.log.levels.WARN) end
end, { desc = "Open Last Task Terminal" })

-- External tools use the existing Snacks terminal instead of wrapper plugins.
map("n", "<leader>vv", function() Snacks.terminal.toggle({ "lazydocker" }, { win = { position = "float" } }) end, { desc = "Lazydocker" })
map("n", "<leader>vc", function() Snacks.terminal.toggle({ "docker", "compose", "up" }, { cwd = vim.fn.getcwd() }) end, { desc = "Compose Up" })
map("n", "<leader>vC", function() Snacks.terminal.open({ "docker", "compose", "down" }, { cwd = vim.fn.getcwd() }) end, { desc = "Compose Down" })
map("n", "<leader>vs", function()
	local hosts = {}
	for _, file in ipairs(vim.fs.find({ "config" }, { path = vim.fn.expand("~/.ssh"), type = "file", limit = math.huge })) do
		for line in io.lines(file) do
			local host = line:match("^%s*[Hh]ost%s+([^%s*?!]+)%s*$")
			if host then hosts[#hosts + 1] = host end
		end
	end
	if #hosts == 0 then
		vim.ui.input({ prompt = "SSH host: " }, function(host)
			if host and host ~= "" then Snacks.terminal.open({ "ssh", host }) end
		end)
		return
	end
	vim.ui.select(hosts, { prompt = "SSH host" }, function(host)
		if host then Snacks.terminal.open({ "ssh", host }) end
	end)
end, { desc = "SSH Connect" })
map("n", "<leader>vo", function()
	local hosts = {}
	for _, file in ipairs(vim.fs.find({ "config" }, { path = vim.fn.expand("~/.ssh"), type = "file", limit = math.huge })) do
		for line in io.lines(file) do
			local host = line:match("^%s*[Hh]ost%s+([^%s*?!]+)%s*$")
			if host then hosts[#hosts + 1] = host end
		end
	end
	local function open_oil_ssh(host)
		if not host or host == "" then return end
		vim.ui.input({ prompt = "Remote path (" .. host .. "): ", default = "" }, function(path)
			if path == nil then return end
			vim.cmd("edit oil-ssh://" .. host .. "/" .. path)
		end)
	end
	if #hosts == 0 then
		vim.ui.input({ prompt = "SSH host: " }, open_oil_ssh)
		return
	end
	vim.ui.select(hosts, { prompt = "Oil SSH host" }, open_oil_ssh)
end, { desc = "SSH Browse/Edit (Oil)" })
map("t", "<C-/>", "<cmd>close<cr>", { desc = "Hide Terminal" })
map("t", "<Esc>", [[<C-\><C-n>]], { desc = "Terminal Normal Mode" })
map("t", "jk", [[<C-\><C-n>]], { desc = "Terminal Normal Mode" })

-- Snacks Scratch Buffer (快速记事本)
map("n", "<leader>sn", function()
	Snacks.scratch()
end, { desc = "Toggle Scratch Buffer" })
-- 插入模式下 jk 退出到 Normal 模式
map("i", "jk", "<Esc>", { desc = "Exit Insert Mode" })

-- 顺便建议也加一个，防止有时候手快按成 kj
map("i", "kj", "<Esc>", { desc = "Exit Insert Mode" })

map("n", "<leader>cd", function()
  vim.diagnostic.open_float({
    scope = "line",
    border = "rounded",
    focusable = false,
    source = "always", 
  })
end, { desc = "Line Diagnostics" })
map({ "n", "v" }, "<C-_>", "gc", { remap = true, desc = "Toggle Comment" })
map({ "n", "v" }, "<C-/>", "gc", { remap = true, desc = "Toggle Comment" })

-- 3. 快速在下方/上方插入注释行（配合原生 gcc 与 ts-comments）
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Comment Above" })

-- 4. 行尾注释 (A 代表 Append)
map("n", "gcA", function()
	local ok, comments = pcall(require, "ts-comments.comments")
	local cs = (ok and comments.get(vim.bo.filetype)) or vim.bo.commentstring
	if not cs or cs == "" then cs = "# %s" end
	local left, right = cs:match("^(.-)%s*%%s%s*(.*)$")
	if not left then left, right = cs, "" end
	left = left .. " "
	if right ~= "" then right = " " .. right end
	local row = vim.api.nvim_win_get_cursor(0)[1]
	local line = vim.api.nvim_get_current_line()
	local prefix = (line ~= "" and not line:match("%s$")) and " " or ""
	vim.api.nvim_set_current_line(line .. prefix .. left .. right)
	if right == "" then
		vim.cmd("startinsert!")
	else
		vim.api.nvim_win_set_cursor(0, { row, #line + #prefix + #left })
		vim.cmd("startinsert")
	end
end, { desc = "Comment at end of line" })
map("n", "K", function()
	vim.lsp.buf.hover()
end, { desc = "Hover / Focus Documentation" })
map({ "n", "i", "s" }, "<c-f>", function()
	if not require("noice.lsp").scroll(4) then
		return "<c-f>"
	end
end, { silent = true, expr = true, desc = "Scroll Hover Forward" })
map({ "n", "i", "s" }, "<c-b>", function()
	if not require("noice.lsp").scroll(-4) then
		return "<c-b>"
	end
end, { silent = true, expr = true, desc = "Scroll Hover Backward" })

-- 宏展开
map("n", "<leader>me", function()
	local ft = vim.bo.filetype
	if ft == "rust" then
		local params = vim.lsp.util.make_position_params(0, "utf-8")
		vim.lsp.buf_request(0, "rust-analyzer/expandMacro", params, function(err, result)
			if err or not result or not result.expansion then
				vim.notify("No macro at cursor", vim.log.levels.WARN)
				return
			end
			vim.schedule(function()
				local lines = vim.split(result.expansion, "\n")
				local width = math.floor(vim.o.columns * 0.5)
				vim.cmd("botright vnew")
				vim.api.nvim_win_set_width(0, width)
				local buf = vim.api.nvim_get_current_buf()
				vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
				vim.bo[buf].filetype = "rust"
				vim.bo[buf].buftype = "nofile"
				vim.bo[buf].bufhidden = "wipe"
				vim.bo[buf].modifiable = false
				vim.api.nvim_buf_set_name(buf, "Macro: " .. (result.name or "expansion"))
				-- q 关闭
				vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
			end)
		end)
	else
		vim.notify("No macro expand for: " .. ft, vim.log.levels.WARN)
	end
end, { desc = "Expand Macro" })

map("n", "<leader>mE", function()
	local ft = vim.bo.filetype
	if ft == "rust" then
		-- 展开整个文件：cargo expand
		local mod = vim.fn.expand("%:t:r")
		-- main.rs 不传模块名，其他文件传模块名
		local cmd = mod == "main" and "cargo expand" or ("cargo expand " .. mod)
		vim.notify("Running cargo expand...", vim.log.levels.INFO)
		local stdout_lines = {}
		vim.fn.jobstart(cmd, {
			cwd = vim.fn.getcwd(),
			stdout_buffered = true,
			stderr_buffered = true,
			on_stdout = function(_, data)
				for _, line in ipairs(data or {}) do
					if line ~= "" then table.insert(stdout_lines, line) end
				end
			end,
			on_exit = function()
				vim.schedule(function()
					if #stdout_lines == 0 then
						vim.notify("cargo expand: no output", vim.log.levels.WARN)
						return
					end
					local width = math.floor(vim.o.columns * 0.5)
					vim.cmd("botright vnew")
					vim.api.nvim_win_set_width(0, width)
					local buf = vim.api.nvim_get_current_buf()
					vim.api.nvim_buf_set_lines(buf, 0, -1, false, stdout_lines)
					vim.bo[buf].filetype = "rust"
					vim.bo[buf].buftype = "nofile"
					vim.bo[buf].bufhidden = "wipe"
					vim.bo[buf].modifiable = false
					vim.api.nvim_buf_set_name(buf, "cargo expand: " .. mod)
					vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
				end)
			end,
		})
	elseif ft == "c" or ft == "cpp" then
		-- clangd 的 textDocument/ast 请求
		local params = vim.lsp.util.make_position_params(0, "utf-8")
		vim.lsp.buf_request(0, "textDocument/ast", params, function(err, result)
			if err or not result then
				vim.notify("No AST node at cursor", vim.log.levels.WARN)
				return
			end
			local lines = {}
			local function dump(node, indent)
				table.insert(lines, indent .. (node.role or "") .. ": " .. (node.kind or "") .. " " .. (node.detail or ""))
				for _, child in ipairs(node.children or {}) do
					dump(child, indent .. "  ")
				end
			end
			dump(result, "")
			vim.lsp.util.open_floating_preview(lines, "plaintext", { border = "rounded" })
		end)
	else
		vim.notify("No macro expand for: " .. ft, vim.log.levels.WARN)
	end
end, { desc = "Expand Macro / AST" })

-- 快捷启动调试 (自动检测语言)
map("n", "<F9>", function()
	local ft = vim.bo.filetype
	local dap = require("dap")
	if vim.tbl_contains({ "go", "c", "cpp", "rust", "python", "javascript", "javascriptreact", "typescript", "typescriptreact" }, ft) then
		dap.continue()
	else
		vim.notify("No debug config for: " .. ft, vim.log.levels.WARN)
	end
end, { desc = "Start/Continue Debug" })
map("n", "<F10>", function() require("dap").step_over() end, { desc = "Debug Step Over" })
map("n", "<F11>", function() require("dap").step_into() end, { desc = "Debug Step Into" })
map("n", "<S-F11>", function() require("dap").step_out() end, { desc = "Debug Step Out" })

-- 快速运行当前文件
local _runner_buf = nil
map("n", "<leader>cr", function()
	-- 如果已有 runner 窗口，先关掉并杀进程
	if _runner_buf and vim.api.nvim_buf_is_valid(_runner_buf) then
		local chan = vim.bo[_runner_buf].channel
		if chan and chan > 0 then
			pcall(vim.fn.jobstop, chan)
		end
		for _, win in ipairs(vim.fn.win_findbuf(_runner_buf)) do
			pcall(vim.api.nvim_win_close, win, true)
		end
		pcall(vim.api.nvim_buf_delete, _runner_buf, { force = true })
		_runner_buf = nil
	end

	local ft = vim.bo.filetype
	local file = vim.fn.expand("%:p")
	local dir = vim.fn.expand("%:p:h")
	local escaped_file = vim.fn.shellescape(file)
	local escaped_dir = vim.fn.shellescape(dir)
	local output = vim.fn.shellescape(vim.fn.tempname())
	local cmds = {
		python = "python3 " .. escaped_file,
		javascript = "node " .. escaped_file,
		typescript = "npx tsx " .. escaped_file,
		lua = "lua " .. escaped_file,
		go = "go run " .. escaped_file,
		rust = "cargo run",
		c = "cd " .. escaped_dir .. " && gcc -o " .. output .. " " .. escaped_file .. " && " .. output,
		cpp = "cd " .. escaped_dir .. " && g++ -std=c++20 -o " .. output .. " " .. escaped_file .. " && " .. output,
		sh = "bash " .. escaped_file,
		zsh = "zsh " .. escaped_file,
	}
	local cmd = cmds[ft]
	if not cmd then
		vim.notify("No run command for filetype: " .. ft, vim.log.levels.WARN)
		return
	end

	vim.cmd("botright new | resize " .. math.floor(vim.o.lines * 0.3))
	vim.fn.termopen(cmd)
	_runner_buf = vim.api.nvim_get_current_buf()
	vim.bo[_runner_buf].buflisted = false
	-- 自动滚动到底部
	local runner_win = vim.api.nvim_get_current_win()
	vim.api.nvim_buf_attach(_runner_buf, false, {
		on_lines = function()
			if vim.api.nvim_win_is_valid(runner_win) and vim.api.nvim_buf_is_valid(_runner_buf) then
				local count = vim.api.nvim_buf_line_count(_runner_buf)
				pcall(vim.api.nvim_win_set_cursor, runner_win, { count, 0 })
			end
		end,
	})
	-- q 或再按 <leader>cr 关窗口并杀进程
	vim.keymap.set("n", "q", function()
		local chan = vim.bo[_runner_buf].channel
		if chan and chan > 0 then pcall(vim.fn.jobstop, chan) end
		pcall(vim.api.nvim_buf_delete, _runner_buf, { force = true })
		_runner_buf = nil
	end, { buffer = _runner_buf, silent = true })
	vim.cmd("wincmd p") -- 回到原窗口
end, { desc = "Run Current File" })

-- Project build profiles. Overseer handles project-specific targets/scripts.
map("n", "<leader>rr", function() Snacks.terminal.open({ "cargo", "run" }, { cwd = vim.fn.getcwd() }) end, { desc = "Cargo Run Debug" })
map("n", "<leader>rR", function() Snacks.terminal.open({ "cargo", "run", "--release" }, { cwd = vim.fn.getcwd() }) end, { desc = "Cargo Run Release" })
map("n", "<leader>rb", function() Snacks.terminal.open({ "cargo", "build" }, { cwd = vim.fn.getcwd() }) end, { desc = "Cargo Build Debug" })
map("n", "<leader>rB", function() Snacks.terminal.open({ "cargo", "build", "--release" }, { cwd = vim.fn.getcwd() }) end, { desc = "Cargo Build Release" })
map("n", "<leader>rd", "<cmd>RustLsp debuggables<cr>", { desc = "Rust Debuggable" })
map("n", "<leader>rt", "<cmd>RustLsp testables<cr>", { desc = "Rust Testable" })
map("n", "<leader>ro", "<cmd>RustLsp openCargo<cr>", { desc = "Open Cargo.toml" })
map("n", "<leader>rk", function() vim.cmd.RustLsp({ "flyCheck", "run" }) end, { desc = "Cargo Clippy Check" })

map("n", "<leader>ls", function()
	local root = vim.fs.root(0, { "package.json", ".git" }) or vim.fn.expand("%:p:h")
	local file = vim.fn.expand("%:p")
	local rel = vim.startswith(file, root .. "/") and file:sub(#root + 1) or nil
	local module = require("config.tools").extension("ritwickdey.liveserver-*", "node_modules/live-server")
	if not module then return vim.notify("live-server extension not found", vim.log.levels.ERROR) end
	local script = ([[const s=require(%q);s.start({root:%q,file:%s,host:'127.0.0.1',port:5500,open:true});]]):format(module, root, rel and string.format("%q", rel) or "null")
	Snacks.terminal.toggle({ "node", "-e", script }, { cwd = root })
end, { desc = "Live Server Toggle" })

-- Open PDF (or compile Typst -> PDF) in Zathura / Sioyek
local function open_pdf_with(viewer)
	local file = vim.fn.expand("%:p")
	local ft = vim.bo.filetype
	local function launch(pdf)
		vim.system({ viewer, pdf }, { detach = true })
	end
	if file:lower():match("%.pdf$") then
		launch(file)
		return
	end
	if ft == "typst" then
		local pdf = file:gsub("%.typ$", ".pdf")
		vim.notify("Compiling Typst -> PDF...", vim.log.levels.INFO)
		vim.system({ "typst", "compile", file, pdf }, {}, vim.schedule_wrap(function(res)
			if res.code ~= 0 then
				vim.notify("typst compile failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
				return
			end
			launch(pdf)
		end))
		return
	end
	local sibling = vim.fn.expand("%:p:r") .. ".pdf"
	if vim.uv.fs_stat(sibling) then
		launch(sibling)
	else
		vim.notify("No PDF found for current buffer", vim.log.levels.WARN)
	end
end
map("n", "<leader>lz", function() open_pdf_with("zathura") end, { desc = "Open PDF in Zathura" })
map("n", "<leader>lS", function() open_pdf_with("sioyek") end, { desc = "Open PDF in Sioyek" })
map("n", "<leader>lt", function()
	local file = vim.fn.expand("%:p")
	local ft = vim.bo.filetype
	local function spawn_kitty(title, cmd)
		if vim.env.KITTY_LISTEN_ON and vim.env.KITTY_LISTEN_ON ~= "" then
			vim.system({ "kitty", "@", "launch", "--type=window", "--location=vsplit", "--title", title, unpack(cmd) }, { detach = true })
		else
			vim.system({ "kitty", "--title", title, unpack(cmd) }, { detach = true })
		end
	end
	if ft == "typst" then
		local pdf = file:gsub("%.typ$", ".pdf")
		local script = table.concat({
			"typst compile " .. vim.fn.shellescape(file) .. " " .. vim.fn.shellescape(pdf) .. " || { echo ''; printf 'Press Enter to close...'; read -r _; exit 1; }",
			"typst watch " .. vim.fn.shellescape(file) .. " " .. vim.fn.shellescape(pdf) .. " >/dev/null 2>&1 &",
			"wpid=$!",
			"trap 'kill $wpid 2>/dev/null || true' EXIT INT TERM",
			"tdf " .. vim.fn.shellescape(pdf),
		}, "\n")
		spawn_kitty("Typst PDF: " .. vim.fn.fnamemodify(pdf, ":t"), { "sh", "-c", script })
		return
	end
	local pdf = file:lower():match("%.pdf$") and file or (vim.fn.expand("%:p:r") .. ".pdf")
	if vim.uv.fs_stat(pdf) then
		spawn_kitty("PDF: " .. vim.fn.fnamemodify(pdf, ":t"), { "tdf", pdf })
	else
		vim.notify("No PDF found for current buffer", vim.log.levels.WARN)
	end
end, { desc = "Live PDF Preview in Terminal (tdf)" })

-- C/C++ header/source switch
map("n", "go", "<cmd>ClangdSwitchSourceHeader<cr>", { desc = "Switch Header/Source" })
map("n", "gO", "<cmd>split | ClangdSwitchSourceHeader<cr>", { desc = "Switch Header/Source (split)" })

-- Toggle inlay hints
map("n", "<leader>ci", function()
	if vim.lsp.inlay_hint then
		vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
	end
end, { desc = "Toggle Inlay Hints" })

-- Toggle diagnostics
map("n", "<leader>cD", function()
	vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Toggle Diagnostics" })

-- Emacs-style keybinds in cmdline/insert
map("c", "<C-a>", "<Home>")
map("c", "<C-e>", "<End>")
map("c", "<C-f>", "<C-Right>")
map("c", "<C-b>", "<C-Left>")
map("i", "<C-a>", "<Cmd>normal! ^<CR>")
map("i", "<C-e>", "<End>")
