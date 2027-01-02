local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local widget = reborn:CreateWidget({
    Title = "Controls",
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
    Id = "ExampleControls",
    Width = 240,
    Height = "Auto",
})

local meter = widget:ProgressBar({ Text = "Volume", Value = 65 })

widget:Slider("volume", {
    Text = "Volume",
    Value = 65,
    Suffix = "%",
    Callback = function(value)
        meter:Set(value)
    end,
})

widget:Keybind({
    Text = "Collapse",
    Value = "K",
    Callback = function()
        widget:ToggleCollapsed()
    end,
})

return widget
