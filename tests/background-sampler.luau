local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Color3, Vector2 = roblox.Color3, roblox.Vector2
local fit = roblox.Enum.ScaleType
local source = fs.readFile("lib/BackgroundSampler.luau")
local sampler = assert(loadstring("local Enum = ...\n" .. source))(roblox.Enum)
local red, green, blue = Color3.new(1, 0, 0), Color3.new(0, 1, 0), Color3.new(0, 0, 1)
local pixels = { red, green, green, blue }
local data = {
    Width = 4,
    Height = 1,
    Get = function(i) return pixels[i], 1 end,
}
local function project(mode)
    return sampler.project(data, mode, Vector2.new(64, 64), blue)
end
local crop = project(fit.Crop)
local contain = project(fit.Fit)
local stretch = project(fit.Stretch)
assert(crop(0, 0) == green and crop(1, 1) == green)
assert(not contain(0.5, 0.1))
assert(contain(0, 0.5) == red and contain(1, 0.5) == blue)
assert(stretch(0, 0) == red and stretch(1, 1) == blue)
assert(sampler.dominant(stretch) == green)
assert(sampler.dominant(contain) == green)

data.Get = function() return red, 0.5 end
assert(crop(0.5, 0.5) == blue:Lerp(red, 0.5))
data.Get = function() return nil, 0 end
assert(not sampler.dominant(crop))
print("Background sampling checks passed")
