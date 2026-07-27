local TAG = require("overseer.constants").TAG

local function root(dir, markers)
	local marker = vim.fs.find(markers, { path = dir, upward = true })[1]
		or vim.fs.find(".git", { path = dir, upward = true })[1]
	return marker and vim.fs.dirname(marker)
end

local function executable(name, extension, relative)
	return require("config.tools").executable(name, extension, relative)
end

local function read_json(path)
	local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
	return ok and data or {}
end

local function read_toml(path)
	if not path then return {} end
	local result = vim.system({
		"python3", "-c",
		"import json,sys,tomllib; print(json.dumps(tomllib.load(open(sys.argv[1], 'rb'))))",
		path,
	}, { text = true }):wait()
	local ok, data = pcall(vim.json.decode, result.stdout or "")
	return ok and data or {}
end

local function task_tag(name)
	name = name:lower()
	if name:match("^test") or name:match("^check") then return { TAG.TEST } end
	if name:match("^build") or name:match("^compile") then return { TAG.BUILD } end
	if name:match("^clean") then return { TAG.CLEAN } end
	if name:match("^dev") or name:match("^run") or name:match("^start") or name:match("^serve") or name:match("^preview") then return { TAG.RUN } end
end

local add

local function manifest_tasks(opts)
	local tasks = {}
	local justfile = vim.fs.find({ "justfile", "Justfile", ".justfile" }, { path = opts.dir, upward = true })[1]
	if justfile and vim.fn.executable("just") == 1 then
		local cwd = vim.fs.dirname(justfile)
		local result = vim.system({ "just", "--summary" }, { cwd = cwd, text = true }):wait()
		for name in (result.stdout or ""):gmatch("%S+") do add(tasks, "Just: " .. name, "just", { name }, cwd, task_tag(name)) end
	end
	local misefile = vim.fs.find({ "mise.toml", ".mise.toml" }, { path = opts.dir, upward = true })[1]
	if misefile and vim.fn.executable("mise") == 1 then
		local cwd = vim.fs.dirname(misefile)
		local mise = read_toml(misefile)
		for name in pairs(mise.tasks or {}) do add(tasks, "Mise: " .. name, "mise", { "run", name }, cwd, task_tag(name)) end
	end
	return tasks
end

add = function(tasks, name, cmd, args, cwd, tags, components)
	tasks[#tasks + 1] = {
		name = name,
		tags = tags,
		builder = function()
			return { name = name, cmd = cmd, args = args, cwd = cwd, components = components }
		end,
	}
end

local function typescript_tasks(opts)
	local cwd = root(opts.dir, { "package.json" })
	if not cwd then return {} end
	local package = read_json(cwd .. "/package.json")
	local scripts = package.scripts or {}
	local declared = type(package.packageManager) == "string" and package.packageManager:match("^[^@]+")
	local candidates = {
		declared,
		vim.uv.fs_stat(cwd .. "/pnpm-lock.yaml") and "pnpm",
		vim.uv.fs_stat(cwd .. "/yarn.lock") and "yarn",
		(vim.uv.fs_stat(cwd .. "/bun.lock") or vim.uv.fs_stat(cwd .. "/bun.lockb")) and "bun",
		vim.uv.fs_stat(cwd .. "/package-lock.json") and "npm",
		"npm",
	}
	local manager = "npm"
	for _, candidate in ipairs(candidates) do
		if candidate and vim.fn.executable(candidate) == 1 then manager = candidate break end
	end
	local tasks = {}
	local semantic = {
		build = "TypeScript: Build",
		test = "TypeScript: Test",
		lint = "TypeScript: Lint",
		format = "TypeScript: Format",
		["type-check"] = "TypeScript: Type Check",
		typecheck = "TypeScript: Type Check",
	}
	for name, script in pairs(scripts) do
		local display = semantic[name] or "Package: " .. name
		local components
		if name == "dev" and script:find("vite", 1, true) then
			display = "TypeScript: Vite Dev"
			components = {
				{
					"on_output_parse",
					problem_matcher = {
						owner = "vite",
						pattern = { lua_pat = "^$a", message = 0 },
						background = { activeOnStart = true, endsPattern = { lua_pat = "ready in" } },
					},
				},
				"default",
			}
		end
		add(tasks, display, manager, { "run", name }, cwd, task_tag(name), components)
	end
	local deps = vim.tbl_extend("force", {}, package.dependencies or {}, package.devDependencies or {})
	if scripts.tauri or deps["@tauri-apps/cli"] then
		add(tasks, "Tauri: Dev", manager, { "run", "tauri", "--", "dev" }, cwd, { TAG.RUN })
		add(tasks, "Tauri: Build", manager, { "run", "tauri", "--", "build" }, cwd, { TAG.BUILD })
	end
	if not scripts["type-check"] and not scripts.typecheck then
		local tsc = vim.uv.fs_stat(cwd .. "/node_modules/.bin/tsc") and cwd .. "/node_modules/.bin/tsc" or "npx"
		add(tasks, "TypeScript: Type Check", tsc, tsc == "npx" and { "tsc", "--noEmit" } or { "--noEmit" }, cwd)
	end
	if not scripts.lint then
		add(tasks, "TypeScript: Lint", "oxlint", { "." }, cwd)
	end
	if not scripts.format then
		add(tasks, "TypeScript: Format", "oxfmt", { "--write", "." }, cwd)
	end
	return tasks
end

local function rust_tasks(opts)
	local manifest = vim.fs.find("Cargo.toml", { path = opts.dir, upward = true })[1]
	if not manifest then return {} end
	local cwd = vim.fs.dirname(manifest)
	local metadata = vim.system({ "cargo", "metadata", "--no-deps", "--format-version", "1" }, { cwd = cwd, text = true }):wait()
	local ok, data = pcall(vim.json.decode, metadata.stdout or "")
	if ok and data.workspace_root then cwd = data.workspace_root end
	local tasks = {}
	add(tasks, "Rust: Run", "cargo", { "run" }, cwd, { TAG.RUN })
	add(tasks, "Rust: Build", "cargo", { "build" }, cwd, { TAG.BUILD })
	add(tasks, "Rust: Build Release", "cargo", { "build", "--release" }, cwd, { TAG.BUILD })
	add(tasks, "Rust: Test", "cargo", { "test", "--all-targets", "--all-features" }, cwd, { TAG.TEST })
	add(tasks, "Rust: Clippy", "cargo", { "clippy", "--all-targets", "--all-features", "--", "--no-deps" }, cwd)
	add(tasks, "Rust: Format", "cargo", { "fmt", "--all" }, cwd)
	return tasks
end

local function python_tasks(opts)
	local cwd = root(opts.dir, { "pixi.toml", "pixi.lock", "uv.toml", "uv.lock", "pyproject.toml", "setup.cfg", "requirements.txt" }) or opts.dir
	local file = vim.api.nvim_buf_get_name(0)
	local pyproject_path = vim.fs.find("pyproject.toml", { path = opts.dir, upward = true })[1]
	local pyproject = read_toml(pyproject_path)
	local uv_project = vim.uv.fs_stat(cwd .. "/uv.lock") or vim.uv.fs_stat(cwd .. "/uv.toml") or (pyproject.tool or {}).uv
	local pixi_path = vim.fs.find({ "pixi.toml", "pixi.lock" }, { path = opts.dir, upward = true })[1]
	local tasks = {}
	if pixi_path and vim.fn.executable("pixi") == 1 then
		local pixi_root = vim.fs.dirname(pixi_path)
		local pixi = read_toml(pixi_root .. "/pixi.toml")
		for name in pairs(pixi.tasks or {}) do
			if name:sub(1, 1) ~= "_" then add(tasks, "Pixi: " .. name, "pixi", { "run", name }, pixi_root, task_tag(name)) end
		end
		for _, feature in pairs(pixi.feature or {}) do
			for name in pairs(feature.tasks or {}) do
				if name:sub(1, 1) ~= "_" then add(tasks, "Pixi: " .. name, "pixi", { "run", name }, pixi_root, task_tag(name)) end
			end
		end
		add(tasks, "Python: Run Current File", "pixi", { "run", "python", file }, pixi_root, { TAG.RUN })
		return tasks
	end
	if uv_project and vim.fn.executable("uv") == 1 then
		add(tasks, "Python: Run Current File", "uv", { "run", file }, cwd, { TAG.RUN })
		add(tasks, "UV: Sync", "uv", { "sync" }, cwd)
		for name in pairs(((pyproject.project or {}).scripts) or {}) do
			add(tasks, "UV: " .. name, "uv", { "run", name }, cwd, task_tag(name))
		end
		local serialized = vim.json.encode(pyproject):lower()
		local test = serialized:find("pytest", 1, true) and { "run", "pytest" } or { "run", "python", "-m", "unittest", "discover", "-v" }
		add(tasks, "Python: Test", "uv", test, cwd, { TAG.TEST })
		if serialized:find("pyrefly", 1, true) then add(tasks, "Python: Type Check", "uv", { "run", "pyrefly", "check", cwd }, cwd) end
		if serialized:find("ruff", 1, true) then
			add(tasks, "Python: Lint", "uv", { "run", "ruff", "check", cwd }, cwd)
			add(tasks, "Python: Format", "uv", { "run", "ruff", "format", cwd }, cwd)
		end
		return tasks
	end
	local python = vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV .. "/bin/python" or nil
	for _, candidate in ipairs({ python, cwd .. "/.venv/bin/python", cwd .. "/venv/bin/python" }) do
		if candidate and vim.fn.executable(candidate) == 1 then python = candidate break end
	end
	python = python or "python3"
	local pyrefly = executable("pyrefly", "meta.pyrefly-*", "bin/pyrefly")
	local ruff = executable("ruff", "charliermarsh.ruff-*", "bundled/libs/bin/ruff")
	add(tasks, "Python: Run Current File", python, { file }, cwd, { TAG.RUN })
	local has_pytest = vim.system({ python, "-c", "import pytest" }):wait().code == 0
	add(tasks, "Python: Test", python, has_pytest and { "-m", "pytest" } or { "-m", "unittest", "discover", "-v" }, cwd, { TAG.TEST })
	add(tasks, "Python: Type Check", pyrefly, { "check", cwd }, cwd)
	add(tasks, "Python: Lint", ruff, { "check", cwd }, cwd)
	add(tasks, "Python: Format", ruff, { "format", cwd }, cwd)
	return tasks
end

local function go_tasks(opts)
	local cwd = root(opts.dir, { "go.work", "go.mod" })
	if not cwd then return {} end
	local tasks = {}
	add(tasks, "Go: Run", "go", { "run", "." }, cwd, { TAG.RUN })
	add(tasks, "Go: Build", "go", { "build", "./..." }, cwd, { TAG.BUILD })
	add(tasks, "Go: Test", "go", { "test", "./..." }, cwd, { TAG.TEST })
	add(tasks, "Go: Vet", "go", { "vet", "./..." }, cwd)
	add(tasks, "Go: Format", "go", { "fmt", "./..." }, cwd)
	return tasks
end

local function bats_tasks(opts)
	if vim.fn.executable("bats") ~= 1 then return {} end
	local file = vim.api.nvim_buf_get_name(0)
	local bats_file = file:match("%.bats$") and file
		or vim.fs.find(function(name) return name:match("%.bats$") end, { path = opts.dir, type = "file", limit = 1 })[1]
	if not bats_file and opts.filetype ~= "bats" then return {} end
	local cwd = root(opts.dir, { ".git" }) or opts.dir
	local tasks = {}
	if bats_file then
		add(tasks, "Bats: Current File", "bats", { bats_file }, cwd, { TAG.TEST })
	end
	local test_dirs = {}
	for _, dir in ipairs({ "test", "tests", "spec" }) do
		if vim.uv.fs_stat(cwd .. "/" .. dir) then test_dirs[#test_dirs + 1] = dir end
	end
	if #test_dirs > 0 then
		add(tasks, "Bats: Test Suite", "bats", test_dirs, cwd, { TAG.TEST })
	elseif bats_file then
		add(tasks, "Bats: Recursive", "bats", { "--recursive", cwd }, cwd, { TAG.TEST })
	end
	if vim.fn.executable("shellcheck") == 1 and bats_file then
		add(tasks, "Shell: ShellCheck", "shellcheck", { "--external-sources", bats_file }, cwd)
	end
	return tasks
end

local function cpp_tasks(opts)
	local xmake = vim.fs.find("xmake.lua", { path = opts.dir, upward = true })[1]
	local cwd = xmake and vim.fs.dirname(xmake)
	local tasks = {}
	if cwd then
		add(tasks, "C++: Configure Debug", "xmake", { "f", "-m", "debug" }, cwd)
		add(tasks, "C++: Configure Release", "xmake", { "f", "-m", "release" }, cwd)
		add(tasks, "C++: Build", "xmake", {}, cwd, { TAG.BUILD })
		add(tasks, "C++: Run", "xmake", { "run" }, cwd, { TAG.RUN })
		add(tasks, "C++: Clean", "xmake", { "clean" }, cwd, { TAG.CLEAN })
		local output = vim.system({ "xmake", "show", "-l", "targets" }, { cwd = cwd, text = true, env = { XMAKE_COLORTERM = "nocolor" } }):wait().stdout or ""
		output = output:gsub("\27%[[0-9;]*m", "")
		local tests = {}
		for target in output:gmatch("%S+") do
			if target:lower():find("test", 1, true) then tests[#tests + 1] = target end
		end
		if #tests > 0 then
			local command = vim.iter(tests):map(function(target)
				return "xmake run " .. vim.fn.shellescape(target)
			end):join(" && ")
			add(tasks, "C++: Test", { "sh", "-c", command }, nil, cwd, { TAG.TEST })
		end
	else
		local cmake = vim.fs.find("CMakeLists.txt", { path = opts.dir, upward = true })[1]
		cwd = cmake and vim.fs.dirname(cmake)
		if not cwd then return tasks end
		add(tasks, "C++: Configure Debug", "cmake", { "-S", ".", "-B", "build", "-G", "Ninja", "-DCMAKE_BUILD_TYPE=Debug", "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON" }, cwd)
		add(tasks, "C++: Configure Release", "cmake", { "-S", ".", "-B", "build", "-G", "Ninja", "-DCMAKE_BUILD_TYPE=Release", "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON" }, cwd)
		add(tasks, "C++: Build", "cmake", { "--build", "build" }, cwd, { TAG.BUILD })
		local result = vim.system({ "ninja", "-C", "build", "-t", "targets", "all" }, { cwd = cwd, text = true }):wait()
		local targets = {}
		for line in (result.stdout or ""):gmatch("[^\n]+") do
			local target, rule = line:match("^([^:]+): (.+)$")
			if target and rule:find("EXECUTABLE_LINKER", 1, true) and not target:find("/", 1, true) then targets[target] = true end
		end
		for target in pairs(targets) do
			add(tasks, "CMake: Run " .. target, { "sh", "-c", "cmake --build build --target " .. vim.fn.shellescape(target) .. " && exec " .. vim.fn.shellescape("build/" .. target) }, nil, cwd, { TAG.RUN })
		end
		add(tasks, "C++: Test", "ctest", { "--test-dir", "build", "--output-on-failure" }, cwd, { TAG.TEST })
		add(tasks, "C++: Clean", "cmake", { "--build", "build", "--target", "clean" }, cwd, { TAG.CLEAN })
	end
	if vim.tbl_contains({ "c", "cpp" }, opts.filetype) then
		add(tasks, "C++: Format Current File", "clang-format", { "-i", vim.api.nvim_buf_get_name(0) }, cwd)
	end
	return tasks
end

return {
	generator = function(opts)
		local tasks = {}
		vim.list_extend(tasks, manifest_tasks(opts))
		if vim.fs.find("package.json", { path = opts.dir, upward = true })[1] then vim.list_extend(tasks, typescript_tasks(opts)) end
		if vim.fs.find("Cargo.toml", { path = opts.dir, upward = true })[1] then vim.list_extend(tasks, rust_tasks(opts)) end
		local go_manifest = vim.fs.find({ "go.work", "go.mod" }, { path = opts.dir, upward = true })[1]
			or vim.fs.find({ "go.work", "go.mod" }, { path = vim.fn.getcwd(), upward = true })[1]
		if go_manifest then vim.list_extend(tasks, go_tasks({ dir = vim.fs.dirname(go_manifest), filetype = opts.filetype })) end
		if opts.filetype == "python" or vim.fs.find({ "pixi.toml", "pixi.lock", "uv.toml", "uv.lock", "pyproject.toml" }, { path = opts.dir, upward = true })[1] then
			vim.list_extend(tasks, python_tasks(opts))
		end
		if vim.fs.find({ "xmake.lua", "CMakeLists.txt" }, { path = opts.dir, upward = true })[1] then vim.list_extend(tasks, cpp_tasks(opts)) end
		local has_bats = opts.filetype == "bats"
			or (vim.api.nvim_buf_get_name(0):match("%.bats$") ~= nil)
			or vim.fs.find(function(name) return name:match("%.bats$") end, { path = opts.dir, type = "file", limit = 1 })[1]
		if has_bats then vim.list_extend(tasks, bats_tasks(opts)) end
		return tasks
	end,
}
