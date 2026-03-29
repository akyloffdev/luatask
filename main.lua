local Runner = require("core.runner")
local logger  = require("core.logger")

local function usage()
    io.write("\nUsage:\n")
    io.write("  lua main.lua <task_name>    run a specific task\n")
    io.write("  lua main.lua --list        list all available tasks\n")
    io.write("  lua main.lua --help        show this help message\n\n")
end

local function find_taskfile()
    for _, name in ipairs({ "taskfile.lua", "Taskfile.lua" }) do
        local f = io.open(name, "r")
        if f then f:close(); return name end
    end
    return nil
end

local function load_taskfile(runner, path)
    local _prev_task = _G.task

    _G.task = function(t)
        runner:register(t)
    end

    local chunk, err = loadfile(path)
    if not chunk then
        _G.task = _prev_task
        logger.error("syntax error in taskfile: " .. tostring(err))
        os.exit(1)
    end

    local ok, run_err = pcall(chunk)

    _G.task = _prev_task

    if not ok then
        logger.error("error while loading taskfile: " .. tostring(run_err))
        os.exit(1)
    end
end

local function main(args)
    local taskfile = find_taskfile()
    if not taskfile then
        logger.error("no taskfile.lua found in current directory")
        usage()
        os.exit(1)
    end

    local runner = Runner.new()
    load_taskfile(runner, taskfile)

    local arg1 = args[1]

    if not arg1 or arg1 == "--help" or arg1 == "-h" then
        usage()
        runner:list()
        os.exit(0)
    end

    if arg1 == "--list" or arg1 == "-l" then
        runner:list()
        os.exit(0)
    end

    local overall_start = os.clock()
    local ok = runner:run(arg1)
    local total = os.clock() - overall_start

    logger.divider()
    if ok then
        logger.success(string.format("all done in %.3fs", total))
        os.exit(0)
    else
        logger.error(string.format("run failed after %.3fs", total))
        os.exit(1)
    end
end

main(arg)
