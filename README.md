# luatask

A lightweight task runner and automation engine written in pure Lua 5.4.  
Define your build steps in a `taskfile.lua`, then run them from the command line - no external dependencies, no setup overhead.

---

## Why luatask?

- You already have Lua installed (or it ships with your project)
- You want a scripting layer thats easier to read than a Makefile
- You need task dependencies, colored output, and error handling without pulling in extra tools
- The whole engine is under 300 lines of readable Lua

---

## Requirements

- **Lua 5.4** or newer (`lua -v` to check)
- `luac` on your PATH (comes with the standard Lua installation)
- `zip` command (only needed for the advanced example)

---

## Quick start

```bash
# 1. clone or copy the project
git clone https://github.com/akyloffdev/luatask.git
cd luatask

# 2. copy the example taskfile into the project root
cp examples/taskfile.lua taskfile.lua

# 3. run any task
lua main.lua --list
lua main.lua clean
lua main.lua all
```

---

## How to describe your own tasks

Each task is registered by calling `task { ... }` in `taskfile.lua`.

```lua
task {
    name        = "greet",
    description = "print a hello message",
    depends     = {},
    action      = function(utils)
        print("hello from luatask!")
    end,
}

task {
    name        = "greet-twice",
    description = "depends on greet, then prints again",
    depends     = { "greet" },
    action      = function(utils)
        print("running again after greet finished")
    end,
}
```

The `action` function receives a `utils` table with helper functions:

| Helper | Description |
|---|---|
| `utils.shell(cmd)` | run a shell command, returns `ok, output, exit_code` |
| `utils.file_exists(path)` | check if a file exists |
| `utils.read_file(path)` | read a file to string |
| `utils.write_file(path, content)` | write string to file |
| `utils.mkdir(path)` | create directory (recursive) |
| `utils.copy(src, dst)` | copy file or directory |
| `utils.trim(s)` | strip leading/trailing whitespace |
| `utils.split(s, sep)` | split string into table |

---

## CLI commands

| Command | Description |
|---|---|
| `lua main.lua <task_name>` | run the named task (and its dependencies) |
| `lua main.lua --list` | list all registered tasks with descriptions |
| `lua main.lua --help` | show usage information |

---

## Project structure

```
luatask/
├── main.lua                  entry point; parses CLI args and loads taskfile
├── core/
│   ├── runner.lua            task registry, dependency resolver, executor
│   ├── logger.lua            colored terminal output (ANSI, no libs)
│   └── utils.lua             timer, shell calls, file helpers
├── examples/
│   ├── taskfile.lua          ready-to-use tasks: clean, lint, test, build, all
│   └── taskfile_advanced.lua dependency chain demo: fetch -> compile -> package -> deploy
├── tests/
│   └── test_runner.lua       ~15 assertions covering core behavior
└── README.md                 this file
```

### core/runner.lua

Holds the `Runner` object. `Runner.new()` returns a fresh instance.  
`runner:register(task)` adds a task. `runner:run(name)` resolves the full dependency tree (depth-first, cycle detection included) and executes each task in order, timing each one with `os.clock()`.

### core/logger.lua

Six functions: `info`, `warn`, `error`, `success`, `task_start`, `task_done`.  
Colors come from ANSI escape codes - no external libraries.

### core/utils.lua

Thin wrappers around standard Lua I/O and `io.popen`. `utils.shell` captures both stdout and stderr and returns a boolean success flag plus the raw output string.

---

## Taskfile loading

`main.lua` injects a global `task()` function before loading `taskfile.lua`, so you can call it freely at the top level. The file runs as a plain Lua script - no special syntax needed.

---

## Error handling

Every task `action` runs inside `pcall`. If a task throws an error (or calls `error()`), luatask logs the reason and stops the current run, but the process itself never crashes with an unhandled exception.

---

## Running the tests

```bash
cd luatask
lua tests/test_runner.lua
```

Expected output ends with something like `results: 14 passed, 0 failed`.
