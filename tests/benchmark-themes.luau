local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local source = fs.readFile(process.args[1] or "lib/Theme.luau")
local Theme = assert(loadstring("local Color3, Font, Enum = ...\n" .. source))(roblox.Color3, {
    new = function() end,
    fromEnum = function() end,
}, {FontWeight = {}, Font = {}})

local function measure(name, listeners, sequence, bindings)
    local theme = Theme.Create()
    for _ = 1, listeners do
        local owner = { Parent = true, Destroying = { Once = function() end } }
        theme:Watch(owner, function(frame)
            frame.BackgroundColor3 = theme.Accent
        end)
    end

    for i = 1, bindings or 0 do
        local owner = { Parent = true, Destroying = { Once = function() end } }
        theme:Bind(owner, "TextColor3", i % 10 == 0 and "Accent" or "Text")
    end

    local times = {}
    for trial = 1, 8 do
        local start = os.clock()
        for i = 1, 5000 do
            assert(theme:Set(sequence[(i - 1) % #sequence + 1]))
        end
        if trial > 1 then table.insert(times, (os.clock() - start) * 1000) end
    end
    table.sort(times)
    print(string.format("%s (5000 calls, median of 7): %.2f ms", name, times[4]))
end

measure("Mixed bindings", 0, Theme.Names, 500)
measure("Preset changes", 100, Theme.Names)
measure("Repeated preset", 100, {"Yellow"})
measure("Custom colors", 0, {"#AB9381", "#151525", "#FFFFFF", "#332255"})
