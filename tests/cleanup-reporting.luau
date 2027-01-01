local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local messages = {}
local environment = setmetatable({
    game = {
        GetService = function()
            return {}
        end,
    },
    warn = function(message)
        table.insert(messages, message)
    end,
}, {
    __index = function(_, name)
        return roblox[name] or getfenv()[name]
    end,
})
local chunk = assert(loadstring(fs.readFile("lib/Core.luau")))
setfenv(chunk, environment)
local core = chunk()({ Fonts = {} }, function()
    return {}
end, function() end)
local cleaned = 0
local ok, reason = core.runCleanup(function()
    error("cleanup failure")
end)
assert(not ok and tostring(reason):find("cleanup failure", 1, true))
assert(#messages == 1 and messages[1]:find("Reborn cleanup:", 1, true))
local success, value = core.runCleanup(function(amount)
    cleaned += amount
    return "done"
end, 2)
assert(success and value == "done" and cleaned == 2 and #messages == 1)
print("Cleanup failures remain visible and do not block subsequent cleanup")
