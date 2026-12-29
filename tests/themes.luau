local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Color3 = roblox.Color3
local source = fs.readFile("lib/Theme.luau")
local Theme = assert(loadstring("local Color3, Font, Enum = ...\n" .. source))(Color3, {
    new = function() end,
    fromEnum = function() end,
}, {FontWeight = {}, Font = {}})
local expected = {
    Blue = "2c67c5", Red = "ef4444", Orange = "f97316", Yellow = "eab308",
    Green = "22c55e", Teal = "14b8a6", Purple = "a855f7", Pink = "ec4899",
    Gray = "6b7280", White = "ffffff",
}
local first, second = Theme.Create("White"), Theme.Create("Teal")
local calls, detach = 0, nil
local owner = { Parent = true, Destroying = { Once = function(_, callback) detach = callback end } }
first:Watch(owner, function(instance)
    assert(instance == owner)
    calls += 1
end)
assert(#Theme.Names == 10)
for _, name in ipairs(Theme.Names) do
    assert(first:Set(name))
    assert(first.Accent == Color3.fromHex(expected[name]), name)
    assert(first.OnAccent == Theme.Foreground(first.Accent))
    assert(first.ToggleKnob == (name == "White" and Color3.new() or Color3.new(1, 1, 1)), name)
    assert(first.Selection == Theme.Default.LineStrong)
    assert(first.Preset == name)
    local before = calls
    assert(first:Set(name) and before == calls)
    assert(first.AccentHover ~= first.Accent)
    assert(second.Accent == Theme.Presets.Teal)
    expected[name] = nil
end
assert(not next(expected))
assert(calls == 10)
detach()
assert(first:Set("#000000") and first.Root == Color3.new() and first.Accent ~= first.Root)
assert(not first:Set("#bad") and not first:Set("Missing"))
assert(calls == 10)
for _, value in ipairs({"#ffffee", "#f8ef10", "#151628", "#a410a4", "#ff0000"}) do
    assert(first:Set(value) and first.Preset == nil)
    assert(first.ToggleKnob == Theme.Foreground(first.Accent))
    assert(first:Set(Color3.fromHex(value:sub(2))))
    assert(first.ToggleKnob == Theme.Foreground(first.Accent))
end
assert(first:Set("Yellow") and first.ToggleKnob == Color3.new(1, 1, 1))
assert(first:Set("#eab308") and first.ToggleKnob == Color3.new())
assert(first:Set("#000000") and first.ToggleKnob == Color3.new(1, 1, 1))
local stop = first:Bind(owner, "Color", "Accent")
assert(owner.Color == first.Accent)
assert(first:Set("Green") and owner.Color == first.Accent)
stop()
assert(first:Set("Teal") and owner.Color == Theme.Presets.Green)
local surface = Color3.fromRGB(15, 31, 44)
local legacy = Theme.Create({Surface = surface, Accent = Theme.Presets.Red})
assert(legacy.Surface == surface and legacy.Accent == Theme.Presets.Red)
assert(Theme.Default.Surface ~= surface)
assert(legacy:Set("Pink") and legacy.Surface == surface)
local plain = Theme.Create("Red")
local custom = Theme.Create({ Preset = "Red", AccentHover = surface })
assert(custom.AccentHover == surface)
assert(custom:Set("Red") and custom.AccentHover == plain.AccentHover)
local text = { Parent = true, Destroying = owner.Destroying }
custom:Bind(text, "TextColor3", "Text")
text.TextColor3 = surface
assert(custom:Set("Green") and text.TextColor3 == surface)
assert(custom:Set({ Text = Theme.Presets.Red }) and text.TextColor3 == Theme.Presets.Red)
detach()
custom:Set({ Text = Theme.Presets.Pink })
assert(text.TextColor3 == Theme.Presets.Red)
print("Theme checks passed")
