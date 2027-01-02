local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local window = reborn:CreateWindow({ Title = "Actions", Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png") })
local tab = window:Tab("Actions", "hand")
tab:SetColumns(2)

local actions = tab:AddLeftGroupbox("Actions")
local preview = tab:AddRightGroupbox("Status")
local status = preview:Paragraph("Ready")

actions:Keybind({
    Text = "Turn",
    Value = "C",
    MobileButton = true,
    Callback = function()
        status:Set("Turn")
    end,
})

actions:Keybind({
    Text = "Mark",
    Value = "V",
    Mode = "Toggle",
    MobileButton = true,
    Callback = function(active)
        status:Set(active and "Marked" or "Ready")
    end,
})

actions:Keybind({
    Text = "Run",
    Value = "LeftShift",
    Mode = "Hold",
    MobileButton = true,
    Callback = function(held)
        status:Set(held and "Running" or "Ready")
    end,
})

return window
