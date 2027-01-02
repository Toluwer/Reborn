local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local window = reborn:CreateWindow({
    Title = "Reborn",
    Size = Vector2.new(620, 450),
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
    GlobalSearch = true,
    Config = { Id = "RebornExample", AutoSave = true },
})

local main = window:Tab("Controls", "settings")
main:SetColumns(2)

local general = main:AddLeftGroupbox("General")
local preview = main:AddRightGroupbox({
    Name = "Preview",
    PopOutButton = true,
    Width = 240,
    Height = "Auto",
})

local meter = preview:ProgressBar({ Text = "Volume", Value = 65 })
local enabled = general:Toggle("enabled", {
    Text = "Enabled",
    Value = true,
    Callback = function(value)
        meter:SetDisabled(not value)
    end,
})

general:Input("name", { Text = "Name", Value = "Reborn", MaxLength = 24 })
general:Dropdown("mode", {
    Text = "Mode",
    Options = { "Standard", "Quiet", "Custom" },
    Value = "Standard",
})

local volume = general:Slider("volume", {
    Text = "Volume",
    Value = 65,
    Suffix = "%",
    Callback = function(value)
        meter:Set(value)
    end,
})

local tint = preview:ColorPicker("tint", {
    Text = "Color",
    Value = window.Theme.Accent,
    Callback = function(_, color)
        meter:SetColor(color)
    end,
})

enabled:AddKeyPicker({ Value = "G", SyncToggleState = true })

preview:Button("Reset", function()
    enabled:Set(true, true)
    volume:Set(65, true)
    tint:SetValueRGB(window.Theme.Accent)
end)

local settings = window:Tab("Settings", "settings")
settings:SetColumns(2)
window:ConfigSection(settings)
window:ThemeSection(settings)
window:LoadAutoloadConfig()

return window
