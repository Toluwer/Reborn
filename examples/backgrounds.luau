local Reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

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

local ImageLibrary = {
    { Name = "Slate blue", Source = StaticBackground },
    { Name = "Animated colors", Source = AnimatedBackground },
}

local Window = Reborn:CreateWindow({
    Title = "Background demonstration",
    Size = Vector2.new(620, 420),
    AutoScale = true,
    Background = {
        Source = StaticBackground,
        Fit = "Crop",
        Blur = 0,
        Dim = 0.25,
    },
})

local Appearance = Window:Tab("Appearance", "image")
Appearance:SetColumns(2)

local Library = Appearance:Section("Background library")
local Status = Library:Paragraph("Choose a local image, GIF, or video. Add your files to reborn-backgrounds and refresh.")
local Background = Library:Background({
    Text = "Background",
    Source = StaticBackground,
    Images = ImageLibrary,
    AllowUserChange = true,
    Fit = "Crop",
    Blur = 0,
    Dim = 0.25,
    Resolution = 96,
    Callback = function(source)
        if source == nil then
            Status:Set("Background cleared.")
        elseif source == AnimatedBackground then
            Status:Set("Animated GIF selected.")
        elseif source == StaticBackground then
            Status:Set("Static image selected.")
        else
            Status:Set("Custom background selected.")
        end
    end,
    OnError = function(message)
        Status:Set("Background error: " .. message)
        warn("Background: " .. message)
    end,
})

local Effects = Appearance:Section("Effects")
Effects:ThemePicker({ Value = "Blue" })
Effects:Slider({
    Text = "Dim",
    Min = 0,
    Max = 85,
    Step = 5,
    Value = 25,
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
Effects:Button("Play animated background", function()
    Background:Set(AnimatedBackground)
    Status:Set("Animated GIF selected.")
end)
Effects:Button("Show static background", function()
    Background:Set(StaticBackground)
    Status:Set("Static image selected.")
end)
Effects:Button("Play Roblox video", function()
    Window:SetBackground({
        Source = "rbxassetid://5608384572",
        MediaType = "Video",
        Images = ImageLibrary,
        Fit = "Crop",
        Dim = 0.25,
        Volume = 0,
        OnError = function(message) Status:Set(message) end,
    })
end)
Effects:Button("Play local video", function()
    Background:Set("reborn-backgrounds/demo.mp4")
end)
Effects:Button("Remove background", function()
    Background:Set(nil)
    Status:Set("Background cleared.")
end)

local WidgetDemo = Window:Tab("Widget example", "panels-top-left")
local WidgetSection = WidgetDemo:Section("Independent background")
local DemoWidget

WidgetSection:Button("Open background widget", function()
    if DemoWidget then
        DemoWidget:Destroy()
        DemoWidget = nil
    end
    local Widget = Reborn:CreateWidget({
        Title = "Background preview",
        Width = 290,
        Background = {
            Source = StaticBackground,
            Dim = 0.25,
            Fit = "Crop",
        },
    })
    DemoWidget = Widget
    Widget:Background({
        Text = "Widget background",
        Source = StaticBackground,
        Images = ImageLibrary,
        AllowUserChange = true,
        Resolution = 24,
        Dim = 0.25,
    })
    Widget:Button("Close widget", function()
        Widget:Destroy()
        if DemoWidget == Widget then DemoWidget = nil end
    end)
end)

WidgetSection:Button("Close background widget", function()
    if DemoWidget then
        DemoWidget:Destroy()
        DemoWidget = nil
    end
end)
