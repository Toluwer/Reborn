local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local window = reborn:CreateWindow({ Title = "Appearance", Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"), })
local tab = window:Tab("Appearance", "image")
tab:SetColumns(2)

local source = tab:AddLeftGroupbox("Background")
local effects = tab:AddRightGroupbox("Effects")
local background = source:Background({
    Text = "Image",
    Source = "Yosemite",
    AllowUserChange = true,
    Dim = 0.25,
})

effects:ThemePicker({ Value = "Blue" })
effects:Slider({
    Text = "Dim",
    Max = 85,
    Value = 25,
    Suffix = "%",
    Callback = function(value)
        background:SetDim(value / 100)
    end,
})
effects:Slider({
    Text = "Opacity",
    Value = 100,
    Suffix = "%",
    Callback = function(value)
        background:SetOpacity(value / 100)
    end,
})

return window
