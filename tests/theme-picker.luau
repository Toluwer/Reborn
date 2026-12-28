local fs = require("@lune/fs")
local pending = {}
local task = { spawn = function(fn) table.insert(pending, fn) end }
local createPicker = assert(loadstring("local task = ...\n" .. fs.readFile("lib/Components/ThemePicker.luau")))(task)

local current, changed, snapshot, lens
local function pickBackground(value)
    snapshot = value
    changed()
end

local function control()
    return {
        Set = function() end,
        SetEnabled = function() end,
        SetOptions = function() end,
        Destroy = function() end,
        Button = { Destroying = { Once = function() end } },
    }
end

local signal = {}
function signal:Connect(fn)
    changed = fn
    return { Disconnect = function() changed = nil end }
end

local ctx = {
    backgroundHost = { GetAttributeChangedSignal = function() return signal end },
    background = { Snapshot = function() return snapshot end },
    theme = { Preset = "Blue", Set = function(_, value) current = value end },
    addDropdown = control,
    addButton = control,
}
local sampler = {
    read = function(_, source)
        if source.broken then error("unavailable") end
        return source.color
    end,
    project = function(color) return color end,
    dominant = function(color) return color end,
}
local function openLens(_, _, _, color)
    lens = color
    return { Destroy = function() lens = nil end }
end
local presets = { Names = {"Blue", "Red"}, Presets = { Blue = true, Red = true } }
local picker = createPicker(ctx, presets, sampler, openLens)({}, { Value = "Auto" })
assert(current == "Blue")
pickBackground({color = "first"})
pickBackground({color = "second"})
pending[2]()
pending[1]()
assert(current == "second")
picker:Pick()
pickBackground(nil)
pending[3]()
assert(not lens and current == "Blue")
pickBackground({color = "third"})
picker:Set("Red", true)
pending[4]()
assert(current == "Red")
pickBackground({broken = true})
picker:Set("Auto", true)
pending[5]()
assert(current == "Red")
assert(not picker:Set("Auto", true))
pickBackground({color = "fourth"})
pending[6]()
assert(current == "fourth")
picker:Pick()
pending[7]()
assert(lens == "fourth")
pickBackground({color = "fifth"})
assert(not lens)
picker:Destroy()
pending[8]()
assert(current == "fourth" and not changed)
print("Theme picker lifecycle checks passed")
