task {
    name        = "clean",
    description = "remove temp files and the dist directory",
    depends     = {},
    action      = function(u)
        print("cleaning up build artifacts...")
        os.execute("rm -rf dist")
        os.execute("find . -name '*.tmp' -delete 2>/dev/null")
        os.execute("find . -name '*.log' -not -path './.git/*' -delete 2>/dev/null")
        print("workspace is clean now")
    end,
}

task {
    name        = "lint",
    description = "check syntax of all .lua files using luac",
    depends     = {},
    action      = function(u)
        print("checking lua syntax...")
        local handle = io.popen("find . -name '*.lua' -not -path './.git/*' 2>/dev/null")
        if not handle then
            error("could not list lua files")
        end
        local files = handle:read("*a")
        handle:close()

        local failed = {}
        for file in files:gmatch("[^\n]+") do
            local ok, out = u.shell("luac -p " .. file)
            if not ok then
                failed[#failed + 1] = file
                print("  BAD  " .. file)
                if out and #out > 0 then
                    print("       " .. out:match("^(.-)%s*$"))
                end
            else
                print("  ok   " .. file)
            end
        end

        if #failed > 0 then
            error(#failed .. " file(s) failed syntax check")
        end
        print("all files look good")
    end,
}

task {
    name        = "test",
    description = "run the test suite in tests/test_runner.lua",
    depends     = {},
    action      = function(u)
        print("running tests...")
        local ok, out = u.shell("lua tests/test_runner.lua")
        if out and #out > 0 then
            io.write(out)
        end
        if not ok then
            error("tests failed")
        end
    end,
}

task {
    name        = "build",
    description = "copy project files into the dist/ directory",
    depends     = {},
    action      = function(u)
        print("building project into dist/...")
        u.mkdir("dist")
        u.mkdir("dist/core")
        u.mkdir("dist/examples")

        local files = {
            { "main.lua",              "dist/main.lua" },
            { "core/runner.lua",       "dist/core/runner.lua" },
            { "core/logger.lua",       "dist/core/logger.lua" },
            { "core/utils.lua",        "dist/core/utils.lua" },
            { "examples/taskfile.lua", "dist/examples/taskfile.lua" },
        }

        for _, pair in ipairs(files) do
            local ok, err = u.copy(pair[1], pair[2])
            if ok then
                print("  copied " .. pair[1] .. " -> " .. pair[2])
            else
                print("  warning: could not copy " .. pair[1])
            end
        end

        print("build complete, output is in dist/")
    end,
}

task {
    name        = "all",
    description = "run the full pipeline: clean -> lint -> test -> build",
    depends     = { "clean", "lint", "test", "build" },
    action      = function(u)
        print("full pipeline finished successfully!")
    end,
}
