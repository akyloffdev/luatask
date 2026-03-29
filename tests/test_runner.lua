package.path = "./?.lua;../?.lua;" .. package.path

local Runner = require("core.runner")
local utils  = require("core.utils")

local passed = 0
local failed = 0

local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then
        io.write("  pass  " .. name .. "\n")
        passed = passed + 1
    else
        io.write("  FAIL  " .. name .. "\n")
        io.write("        " .. tostring(err) .. "\n")
        failed = failed + 1
    end
end

local function make_runner()
    return Runner.new()
end

io.write("\n=== luatask test suite ===\n\n")

test("runner can be created", function()
    local r = make_runner()
    assert(r ~= nil, "runner should not be nil")
end)

test("register a valid task", function()
    local r = make_runner()
    r:register({
        name   = "hello",
        action = function() end,
    })
    assert(r.tasks["hello"] ~= nil, "task should be registered")
end)

test("register fails without name", function()
    local r = make_runner()
    local ok = pcall(function()
        r:register({ action = function() end })
    end)
    assert(not ok, "should have raised an error")
end)

test("register fails without action", function()
    local r = make_runner()
    local ok = pcall(function()
        r:register({ name = "no-action" })
    end)
    assert(not ok, "should have raised an error")
end)

test("run unknown task returns false", function()
    local r = make_runner()
    local ok = r:run("nonexistent")
    assert(ok == false, "should return false for unknown task")
end)

test("task action is called on run", function()
    local r    = make_runner()
    local called = false
    r:register({
        name   = "check",
        action = function() called = true end,
    })
    local ok = r:run("check")
    assert(ok == true,  "run should return true")
    assert(called,      "action should have been called")
end)

test("pcall catches task error without crash", function()
    local r = make_runner()
    r:register({
        name   = "boom",
        action = function() error("intentional failure") end,
    })
    local ok = r:run("boom")
    assert(ok == false, "run should return false on error")
end)

test("dependencies are respected", function()
    local r     = make_runner()
    local order = {}

    r:register({ name = "a", action = function() order[#order+1] = "a" end })
    r:register({
        name    = "b",
        depends = { "a" },
        action  = function() order[#order+1] = "b" end,
    })
    r:register({
        name    = "c",
        depends = { "b" },
        action  = function() order[#order+1] = "c" end,
    })

    r:run("c")
    assert(order[1] == "a", "a should run first")
    assert(order[2] == "b", "b should run second")
    assert(order[3] == "c", "c should run last")
end)

test("circular dependency is detected", function()
    local r = make_runner()
    r:register({ name = "x", depends = { "y" }, action = function() end })
    r:register({ name = "y", depends = { "x" }, action = function() end })
    local ok = r:run("x")
    assert(ok == false, "should fail on circular dependency")
end)

test("completed tasks are not run twice", function()
    local r     = make_runner()
    local count = 0

    r:register({
        name   = "once",
        action = function() count = count + 1 end,
    })
    r:register({
        name    = "alpha",
        depends = { "once" },
        action  = function() end,
    })
    r:register({
        name    = "beta",
        depends = { "once" },
        action  = function() end,
    })
    r:register({
        name    = "both",
        depends = { "alpha", "beta" },
        action  = function() end,
    })

    r:run("both")
    assert(count == 1, "task 'once' should execute only one time, got " .. count)
end)

test("utils.trim removes whitespace", function()
    assert(utils.trim("  hello  ") == "hello")
    assert(utils.trim("\t test\n") == "test")
end)

test("utils.table_contains works correctly", function()
    local t = { "a", "b", "c" }
    assert(utils.table_contains(t, "b") == true)
    assert(utils.table_contains(t, "z") == false)
end)

test("utils.split splits a string", function()
    local parts = utils.split("a,b,c", ",")
    assert(#parts == 3)
    assert(parts[1] == "a" and parts[2] == "b" and parts[3] == "c")
end)

test("runner:reset clears completed list", function()
    local r = make_runner()
    r:register({ name = "r1", action = function() end })
    r:run("r1")
    assert(#r.completed == 1, "completed should have one entry")
    r:reset()
    assert(#r.completed == 0, "completed should be empty after reset")
end)

io.write("\n" .. string.rep("-", 40) .. "\n")
io.write(string.format("results: %d passed, %d failed\n\n", passed, failed))

if failed > 0 then
    os.exit(1)
end
