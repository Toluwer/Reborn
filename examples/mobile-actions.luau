local Reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local Window = Reborn:CreateWindow({
    Title = "Mobile actions",
    Size = Vector2.new(600, 420),
    AutoScale = true,
})

local Main = Window:Tab("Actions", "home")
local Actions = Main:Section("On-screen buttons")

local Turn = Actions:Keybind({
    Text = "Turn",
    Value = "C",
    MobileButton = true,
    MobileLabel = "Turn",
    Callback = function()
        Window:Notify("Turn", "Action triggered")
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
        Window:Notify("Mark", active and "Enabled" or "Disabled")
    end,
})

local Sprint = Actions:Keybind({
    Text = "Sprint",
    Value = "LeftShift",
    Mode = "Hold",
    MobileButton = true,
    MobileLabel = "Run",
    Callback = function(held)
        if held then
            print("Sprint started")
        else
            print("Sprint ended")
        end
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
