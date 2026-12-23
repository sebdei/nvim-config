local function get_jdtls_cache_dir()
	return vim.fn.stdpath("cache") .. "/jdtls"
end

local function get_jdtls_workspace_dir()
	return get_jdtls_cache_dir() .. "/workspace"
end

-- java-debug-adapter and java-test (installed via mason) are extensions of jdtls.
-- They are loaded as bundles and provide debugging and JUnit tests for nvim-dap.
local function get_java_bundles()
	local packages = vim.fn.stdpath("data") .. "/mason/packages"
	local bundles = vim.fn.glob(
		packages .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar",
		true,
		true
	)
	-- Not OSGi bundles, jdtls must not load them
	local excluded = {
		["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
		["jacocoagent.jar"] = true,
	}
	for _, jar in ipairs(vim.fn.glob(packages .. "/java-test/extension/server/*.jar", true, true)) do
		if not excluded[vim.fs.basename(jar)] then
			table.insert(bundles, jar)
		end
	end
	return bundles
end

-- Eclipse formatter profile exported from the project's IntelliJ code style
-- (IntelliJ: Settings > Editor > Code Style > Java > Export > Eclipse XML Profile).
-- Used when present in the project, otherwise jdtls keeps its Eclipse default.
local formatter_file = ".idea/codeStyles/eclipse-formatter.xml"
local formatter_profile = "Project"

local function get_jdtls_jvm_args()
	local env = os.getenv("JDTLS_JVM_ARGS")
	local args = {}
	for a in string.gmatch((env or ""), "%S+") do
		local arg = string.format("--jvm-arg=%s", a)
		table.insert(args, arg)
	end
	return unpack(args)
end

local root_markers1 = {
	-- Multi-module projects
	"mvnw", -- Maven
	-- "gradlew", -- Gradle
	-- "settings.gradle", -- Gradle
	-- "settings.gradle.kts", -- Gradle
	-- Use git directory as last resort for multi-module maven projects
	-- In multi-module maven projects it is not really possible to determine what is the parent directory
	-- and what is submodule directory. And jdtls does not break if the parent directory is at higher level than
	-- actual parent pom.xml so propagating all the way to root git directory is fine
	".git",
}
local root_markers2 = {
	-- Single-module projects
	"build.xml", -- Ant
	"pom.xml", -- Maven
	-- "build.gradle", -- Gradle
	-- "build.gradle.kts", -- Gradle
}

---@type vim.lsp.Config
return {
	---@param dispatchers? vim.lsp.rpc.Dispatchers
	---@param config vim.lsp.ClientConfig
	cmd = function(dispatchers, config)
		local workspace_dir = get_jdtls_workspace_dir()
		local data_dir = workspace_dir

		if config.root_dir then
			data_dir = data_dir .. "/" .. vim.fn.fnamemodify(config.root_dir, ":p:h:t")
		end

		-- 1. Define the base command
		local config_cmd = {
			"jdtls",
			"-data",
			data_dir,
		}

		-- 2. Define the performance tuning arguments
		-- Note: The 'jdtls' wrapper script requires the --jvm-arg= prefix
		local perf_args = {
			"--jvm-arg=-Xmx2g",
			"--jvm-arg=-Xms1g",
			"--jvm-arg=-XX:+UseParallelGC",
			"--jvm-arg=-XX:GCTimeRatio=4",
			"--jvm-arg=-XX:AdaptiveSizePolicyWeight=90",
			"--jvm-arg=-Dsun.zip.disableMemoryMapping=true",
		}

		-- 3. Safely merge the performance args into the main command list
		vim.list_extend(config_cmd, perf_args)

		-- 4. Merge custom JVM args from env (all returned values, called once)
		vim.list_extend(config_cmd, { get_jdtls_jvm_args() })

		return vim.lsp.rpc.start(config_cmd, dispatchers, {
			cwd = config.cmd_cwd,
			env = config.cmd_env,
			detached = config.detached,
		})
	end,
	-- Point jdtls at the project's formatter profile. Mutates config.settings in
	-- place: the client holds the same table and sends it after "initialize".
	before_init = function(_, config)
		if not config.root_dir then
			return
		end
		local path = config.root_dir .. "/" .. formatter_file
		if vim.uv.fs_stat(path) then
			config.settings.java.format = {
				enabled = true,
				settings = { url = path, profile = formatter_profile },
			}
		end
	end,
	filetypes = { "java" },
	root_markers = { root_markers1, root_markers2 },
	init_options = {
		bundles = get_java_bundles(),
		-- lets jdtls serve library classes as jdt:// buffers (nvim-jdtls)
		extendedClientCapabilities = require("jdtls.capabilities"),
	},
	settings = {
		java = {
			-- Kernpunkt: jdtls indexiert, baut aber nicht nach target/
			autobuild = { enabled = false },
			configuration = {
				-- kein automatischer Re-Import bei jedem pom.xml-Save
				updateBuildConfiguration = "interactive",
			},
			maven = {
				downloadSources = true,
			},
			eclipse = {
				downloadSources = true,
			},
			references = {
				includeDecompiledSources = true,
			},
			-- Import order as in the IntelliJ code style: static, java/javax, rest
			completion = {
				importOrder = { "#", "java", "javax", "" },
			},
			implementationsCodeLens = { enabled = false },
			referencesCodeLens = { enabled = false },
		},
	},
}
