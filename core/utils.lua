local utils = {}

function utils.time()
    return os.clock()
end

function utils.elapsed(start)
    return os.clock() - start
end

function utils.shell(cmd)
    local handle = io.popen(cmd .. " 2>&1")
    if not handle then
        return false, "failed to open process for: " .. cmd
    end
    local output = handle:read("*a")
    local ok, _, code = handle:close()
    return ok and (code == 0), output, code
end

function utils.file_exists(path)
    local f = io.open(path, "r")
    if f then
        f:close()
        return true
    end
    return false
end

function utils.read_file(path)
    local f = io.open(path, "r")
    if not f then return nil, "cannot open file: " .. path end
    local content = f:read("*a")
    f:close()
    return content
end

function utils.write_file(path, content)
    local f = io.open(path, "w")
    if not f then return false, "cannot write to: " .. path end
    f:write(content)
    f:close()
    return true
end

function utils.mkdir(path)
    local ok, out, code = utils.shell("mkdir -p " .. path)
    return ok
end

function utils.copy(src, dst)
    local ok, out, code = utils.shell("cp -r " .. src .. " " .. dst)
    return ok, out
end

function utils.trim(s)
    return s:match("^%s*(.-)%s*$")
end

function utils.split(s, sep)
    local result = {}
    local pattern = "([^" .. sep .. "]+)"
    for part in s:gmatch(pattern) do
        result[#result + 1] = part
    end
    return result
end

function utils.table_contains(t, value)
    for _, v in ipairs(t) do
        if v == value then return true end
    end
    return false
end

return utils
