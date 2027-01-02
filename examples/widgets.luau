local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local Controls = reborn:CreateWidget({
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
    Title = "Controls",
    Id = "ExampleControls",
    Width = 280,
    Position = Vector2.new(24, 80),
})

local Status = Controls:Paragraph("Ready")
local Enabled = Controls:Toggle({
    Text = "Enabled",
    Value = true,
    Flag = "enabled",
    Callback = function(value)
        Status:Set(value and "Enabled" or "Paused")
    end,
})

local Volume = Controls:Slider({
    Text = "Volume",
    Min = 0,
    Max = 100,
    Value = 65,
    Suffix = "%",
    Flag = "volume",
})

Controls:Dropdown({
    Text = "Mode",
    Options = { "Normal", "Quiet", "Manual" },
    Value = "Normal",
    Flag = "mode",
})

local Actions = Controls:Row()
Actions:Button("Reset", function()
    Enabled:Set(true)
    Volume:Set(65)
    Status:Set("Controls reset")
end)
Actions:Button({
    Text = "Save",
    Primary = true,
    Callback = function()
        Status:Set(Controls:SaveConfig("default") and "Saved" or "Save failed")
    end,
})

Controls:Keybind({
    Text = "Collapse",
    Value = "K",
    Callback = function(_, _, processed)
        if not processed then
            Controls:ToggleCollapsed()
        end
    end,
})

return Controls
