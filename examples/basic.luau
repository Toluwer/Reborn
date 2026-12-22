local Reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local Window = Reborn:CreateWindow({
    Title = "Controls",
    Size = Vector2.new(620, 420),
    AutoScale = true,
})

local Main = Window:Tab("Main", "home")
Main:SetColumns(2)

local General = Main:Section("General")
local Enabled = General:Toggle({
    Text = "Enabled",
    Value = true,
    Flag = "enabled",
})
General:Dropdown({
    Text = "Mode",
    Options = { "Standard", "Precise", "Automatic" },
    Value = "Standard",
    Flag = "mode",
})
General:Keybind({
    Text = "Show interface",
    Value = "Right Shift",
    Callback = function(_, _, processed)
        if not processed then Window:Toggle() end
    end,
})
Window.ToggleKey = "Right Shift"

local Display = Main:Section("Display")
local Progress = Display:ProgressBar({
    Text = "Brightness",
    Value = 65,
})
local Brightness = Display:Slider({
    Text = "Brightness",
    Min = 0,
    Max = 100,
    Value = 65,
    Suffix = "%",
    Flag = "brightness",
    Callback = function(value)
        Progress:Set(value)
    end,
})
Display:ColorPicker({
    Text = "Highlight",
    Flag = "highlight",
    Value = "#2C67C5",
})

local Preferences = Main:Section("Preferences")
local Notifications = Preferences:Toggle({
    Text = "Notifications",
    Value = true,
    Callback = function(value)
        Reborn.NotificationsEnabled = value
    end,
})
Preferences:Input({
    Text = "Nickname",
    Value = "",
    Placeholder = "Enter a name",
    Flag = "nickname",
})

local Actions = Main:Section("Actions")
local TurnCount = 0
local TurnStatus = Actions:Paragraph("Turn presses: 0")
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
Actions:Button({
    Text = "Show or remove Turn button",
    Callback = function()
        Turn:SetMobileButton(not Turn:GetMobileButton())
    end,
})
local Buttons = Actions:Row()
Buttons:Button("Reset", function()
    Enabled:Set(true)
    Brightness:Set(65)
    Progress:Set(65)
    Window:Notify("Reset", "Controls returned to defaults")
end)
Buttons:Button({
    Text = "Save",
    Primary = true,
    Callback = function()
        Window:Notify(Window:SaveConfig("default") and "Saved" or "Save failed")
    end,
})
Actions:Button("Load saved settings", function()
    Window:Notify(Window:LoadConfig("default") and "Loaded" or "Profile not found")
end)

local Media = Window:Tab("Images", "image")
local Preview = Media:Section("Image preview")
local defaultUrl = "https://raw.githubusercontent.com/Toluwer/Reborn/main/examples/assets/preview.png"
local Image = Preview:Image({
    Image = defaultUrl,
    Height = 270,
    Title = "Remote image",
    Subtitle = "Loaded from an HTTPS URL",
    ScaleType = "Fit",
    OnError = function(message)
        warn("Image: " .. message)
    end,
})
local Address = Preview:Input({
    Text = "Image URL",
    Value = defaultUrl,
})
Preview:Button({
    Text = "Load image",
    Primary = true,
    Callback = function()
        Image:SetImage(Address.Text)
    end,
})

local Backgrounds = Window:Tab("Backgrounds", "image")
Backgrounds:SetColumns(2)

local StaticBackground = "https://raw.githubusercontent.com/Toluwer/Reborn/main/examples/assets/background-demo.png"
local AnimatedBackground = "https://raw.githubusercontent.com/Toluwer/Reborn/main/examples/assets/background-demo.gif"
local BackgroundOptions = {
    { Name = "Soft gradient", Source = StaticBackground },
    { Name = "Animated waves", Source = AnimatedBackground },
}

local Gallery = Backgrounds:Section("Background library")
local Background = Gallery:Background({
    Text = "Choose a background",
    Source = StaticBackground,
    Images = BackgroundOptions,
    AllowUserChange = true,
    Fit = "Crop",
    Blur = 0,
    Dim = 0.2,
    Resolution = 32,
    OnError = function(message)
        warn("Background: " .. message)
    end,
})

local Effects = Backgrounds:Section("Background effects")
Effects:Slider({
    Text = "Dim",
    Min = 0,
    Max = 85,
    Step = 5,
    Value = 20,
    Suffix = "%",
    Callback = function(value)
        Background:SetDim(value / 100)
    end,
})
Effects:Slider({
    Text = "Opacity",
    Min = 0,
    Max = 100,
    Step = 5,
    Value = 100,
    Suffix = "%",
    Callback = function(value)
        Background:SetOpacity(value / 100)
    end,
})
Effects:Button("Show animated GIF", function()
    Background:Set(AnimatedBackground)
end)
Effects:Button("Show static image", function()
    Background:Set(StaticBackground)
end)
Effects:Button("Clear background", function()
    Background:Set(nil)
end)
