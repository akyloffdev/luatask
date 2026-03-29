local logger = require("core.logger")
local utils  = require("core.utils")

local Runner = {}
Runner.__index = Runner

function Runner.new()
    local self = setmetatable({}, Runner)
    self.tasks     = {}
    self.completed = {}
    self.running   = {}
    return self
end

function Runner:register(task)
    assert(type(task) == "table",  "task must be a table")
    assert(type(task.name) == "string" and #task.name > 0, "task.name must be a non-empty string")
    assert(type(task.action) == "function", "task.action must be a function")

    task.description = task.description or ""
    task.depends     = task.depends     or {}

    if self.tasks[task.name] then
        logger.warn("task '" .. task.name .. "' is already registered, overwriting")
    end

    self.tasks[task.name] = task
end

function Runner:list()
    local names = {}
    for name in pairs(self.tasks) do
        names[#names + 1] = name
    end
    table.sort(names)

    logger.header("Available tasks:")
    logger.divider()

    for _, name in ipairs(names) do
        local task = self.tasks[name]
        local deps = ""
        if #task.depends > 0 then
            deps = "  [needs: " .. table.concat(task.depends, ", ") .. "]"
        end
        io.write(
            string.format("  %-18s %s%s\n",
                "\27[33m" .. name .. "\27[0m",
                task.description,
                "\27[90m" .. deps .. "\27[0m"
            )
        )
    end
    logger.divider()
end

function Runner:_resolve_order(name, order, visited)
    if utils.table_contains(self.completed, name) then return end

    if self.running[name] then
        error("circular dependency detected at task '" .. name .. "'")
    end

    local task = self.tasks[name]
    if not task then
        error("unknown task: '" .. name .. "'")
    end

    self.running[name] = true

    for _, dep in ipairs(task.depends) do
        self:_resolve_order(dep, order, visited)
    end

    self.running[name] = nil

    if not visited[name] then
        visited[name] = true
        order[#order + 1] = name
    end
end

function Runner:run(name)
    if not self.tasks[name] then
        logger.error("no such task: '" .. name .. "'")
        return false
    end

    local order   = {}
    local visited = {}

    local ok, err = pcall(function()
        self:_resolve_order(name, order, visited)
    end)

    if not ok then
        logger.error(err)
        return false
    end

    local all_ok = true

    for _, task_name in ipairs(order) do
        if utils.table_contains(self.completed, task_name) then
            logger.info("skipping '" .. task_name .. "' (already done)")
        else
            all_ok = self:_execute(task_name)
            if not all_ok then
                logger.error("stopping because task '" .. task_name .. "' failed")
                break
            end
        end
    end

    return all_ok
end

function Runner:_execute(name)
    local task  = self.tasks[name]
    local start = utils.time()

    logger.task_start(name)

    local ok, err = pcall(task.action, utils)

    local elapsed = utils.elapsed(start)

    if ok then
        logger.task_done(name, elapsed)
        self.completed[#self.completed + 1] = name
        return true
    else
        logger.task_fail(name, err)
        return false
    end
end

function Runner:reset()
    self.completed = {}
    self.running   = {}
end

return Runner
