local Reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local Window = Reborn:CreateWindow({
    Title = "Backgrounds",
    Background = {
        Fit = "Crop",
        Blur = 0,
        Dim = 0.2,
    },
})

local Appearance = Window:Tab("Appearance", "image")
local Settings = Appearance:Section("Background")
local Background = Settings:Background({
    AllowUserChange = true,
    Images = {},
    Blur = 0,
    Dim = 0.2,
    Fit = "Crop",
    OnError = function(message)
        warn("Background:", message)
    end,
})

Settings:Button({
    Text = "Clear background",
    Callback = function()
        Background:Set(nil)
    end,
})
