local logger = {}

local colors = {
    reset   = "\27[0m",
    bold    = "\27[1m",
    red     = "\27[31m",
    green   = "\27[32m",
    yellow  = "\27[33m",
    cyan    = "\27[36m",
    white   = "\27[37m",
    gray    = "\27[90m",
    magenta = "\27[35m",
}

local function colorize(color, text)
    return colors[color] .. text .. colors.reset
end

function logger.info(msg)
    io.write(colorize("cyan", "[INFO]") .. " " .. msg .. "\n")
end

function logger.warn(msg)
    io.write(colorize("yellow", "[WARN]") .. " " .. msg .. "\n")
end

function logger.error(msg)
    io.write(colorize("red", "[ERROR]") .. " " .. msg .. "\n")
end

function logger.success(msg)
    io.write(colorize("green", "[OK]") .. " " .. msg .. "\n")
end

function logger.task_start(name)
    io.write("\n" .. colorize("bold", colorize("magenta", ">> Task: " .. name)) .. "\n")
end

function logger.task_done(name, elapsed)
    local time_str = string.format("%.3fs", elapsed)
    io.write(colorize("green", "   done") .. " " .. colorize("gray", name .. " finished in " .. time_str) .. "\n")
end

function logger.task_fail(name, err)
    io.write(colorize("red", "   failed") .. " " .. colorize("gray", name) .. "\n")
    io.write(colorize("red", "   reason: ") .. tostring(err) .. "\n")
end

function logger.divider()
    io.write(colorize("gray", string.rep("-", 50)) .. "\n")
end

function logger.header(text)
    io.write(colorize("bold", colorize("cyan", text)) .. "\n")
end

return logger
