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
local defaultImage = "rbxasset://textures/ui/GuiImagePlaceholder.png"
local Image = Preview:Image({
    Image = defaultImage,
    Height = 270,
    Title = "Image preview",
    Subtitle = "Local files and Roblox assets",
    ScaleType = "Fit",
    OnError = function(message)
        warn("Image: " .. message)
    end,
})
local Address = Preview:Input({
    Text = "Local file or asset ID",
    Value = defaultImage,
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

local StaticBackground = "reborn-backgrounds/demo.png"
local AnimatedBackground = "reborn-backgrounds/demo.gif"

if type(writefile) == "function" and type(makefolder) == "function" then
    pcall(makefolder, "reborn-backgrounds")
    local function sample(path, bytes)
        if type(isfile) == "function" and isfile(path) then return end
        pcall(writefile, path, bytes)
    end
    sample(StaticBackground, "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\016\000\000\000\008\008\002\000\000\000\127\020\232\192\000\000\000\009\112\072\089\115\000\000\003\232\000\000\003\232\001\181\123\082\107\000\000\000\021\073\068\065\084\024\149\099\048\240\045\038\009\049\140\106\240\165\065\040\001\000\197\093\120\001\080\160\159\058\000\000\000\000\073\069\078\068\174\066\096\130")
    sample(AnimatedBackground, "\071\073\070\056\057\097\001\000\001\000\128\000\000\255\000\000\000\000\255\033\249\004\004\010\000\000\000\044\000\000\000\000\001\000\001\000\000\002\002\068\001\000\033\249\004\004\010\000\000\000\044\000\000\000\000\001\000\001\000\000\002\002\076\001\000\059")
end
local BackgroundOptions = {
    { Name = "Slate blue", Source = StaticBackground },
    { Name = "Animated colors", Source = AnimatedBackground },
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
    Resolution = 96,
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
