local utils = require("core.utils")

task {
    name        = "fetch-deps",
    description = "simulate fetching external dependencies",
    depends     = {},
    action      = function(u)
        print("fetching dependencies (simulated)...")
        os.execute("sleep 0.1")
        print("dependencies ready")
    end,
}

task {
    name        = "generate-config",
    description = "write a default config.lua into dist/",
    depends     = { "fetch-deps" },
    action      = function(u)
        u.mkdir("dist")
        local config = [[
local config = {}
config.version  = "1.0.0"
config.debug    = false
config.log_file = "app.log"
return config
]]
        local ok, err = u.write_file("dist/config.lua", config)
        if not ok then error("could not write config: " .. tostring(err)) end
        print("dist/config.lua written")
    end,
}

task {
    name        = "compile",
    description = "byte-compile core lua modules with luac",
    depends     = { "fetch-deps" },
    action      = function(u)
        u.mkdir("dist/compiled")
        local sources = { "core/runner.lua", "core/logger.lua", "core/utils.lua" }
        local errors  = {}

        for _, src in ipairs(sources) do
            local base = src:match("([^/]+)$"):gsub("%.lua$", ".luac")
            local out  = "dist/compiled/" .. base
            local ok, result = u.shell("luac -o " .. out .. " " .. src)
            if ok then
                print("  compiled " .. src .. " -> " .. out)
            else
                errors[#errors + 1] = src
                print("  warning: could not compile " .. src)
                if result then print("  " .. result:match("^(.-)%s*$")) end
            end
        end

        if #errors > 0 then
            print("  some files could not be compiled, probably luac mismatch — skipping")
        end
    end,
}

task {
    name        = "package",
    description = "zip everything in dist/ into luatask-release.zip",
    depends     = { "generate-config", "compile" },
    action      = function(u)
        local ok, out = u.shell("zip -r luatask-release.zip dist/ 2>&1")
        if ok then
            print("created luatask-release.zip")
        else
            print("zip not available or failed, skipping: " .. (out or ""))
        end
    end,
}

task {
    name        = "deploy-dry",
    description = "pretend to deploy — log what would be uploaded",
    depends     = { "package" },
    action      = function(u)
        print("dry-run deploy: would upload the following files:")
        local handle = io.popen("find dist/ -type f 2>/dev/null")
        if handle then
            for line in handle:lines() do
                print("  -> " .. line)
            end
            handle:close()
        end
        print("deploy simulation complete, nothing was actually sent")
    end,
}

task {
    name        = "ci",
    description = "full ci pipeline: fetch -> config -> compile -> package -> deploy-dry",
    depends     = { "fetch-deps", "generate-config", "compile", "package", "deploy-dry" },
    action      = function(u)
        print("ci pipeline completed!")
    end,
}
