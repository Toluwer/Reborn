local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local window = reborn:CreateWindow({
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
    Title = "Mobile actions",
    Size = Vector2.new(620, 450),
})

local Main = window:Tab("Actions", "home")
local Actions = Main:Section("On-screen buttons")
local TurnCount = 0
local TurnStatus = Actions:Paragraph("Turn presses: 0")
local MarkStatus = Actions:Paragraph("Mark: off")
local SprintStatus = Actions:Paragraph("Sprint: idle")

local Turn = Actions:Keybind({
    Text = "Turn",
    Value = "C",
    MobileButton = true,
    MobileLabel = "Turn",
    Callback = function()
        TurnCount = TurnCount + 1
        TurnStatus:Set("Turn presses: " .. TurnCount)
    end,
})

local Enabled = false
local Mark = Actions:Keybind({
    Text = "Mark",
    Value = "V",
    Mode = "Toggle",
    MobileButton = true,
    MobileLabel = "Mark",
    Callback = function(active)
        Enabled = active
        MarkStatus:Set(active and "Mark: on" or "Mark: off")
    end,
})

local Sprint = Actions:Keybind({
    Text = "Sprint",
    Value = "LeftShift",
    Mode = "Hold",
    MobileButton = true,
    MobileLabel = "Run",
    Callback = function(held)
        SprintStatus:Set(held and "Sprint: running" or "Sprint: idle")
    end,
})

local Visibility = Main:Section("Visibility")
Visibility:Button("Show or remove Turn", function()
    Turn:SetMobileButton(not Turn:GetMobileButton())
end)
Visibility:Button("Show or remove Mark", function()
    Mark:SetMobileButton(not Mark:GetMobileButton())
end)
Visibility:Button("Show or remove Sprint", function()
    Sprint:SetMobileButton(not Sprint:GetMobileButton())
end)

return window
