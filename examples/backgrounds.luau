local Reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local StaticBackground = "https://raw.githubusercontent.com/Toluwer/Reborn/main/examples/assets/background-demo.png"
local AnimatedBackground = "https://raw.githubusercontent.com/Toluwer/Reborn/main/examples/assets/background-demo.gif"

local ImageLibrary = {
    { Name = "Soft gradient", Source = StaticBackground },
    { Name = "Animated waves", Source = AnimatedBackground },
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
local Status = Library:Paragraph("Choose the image or animated GIF below.")
local Background = Library:Background({
    Text = "Background",
    Source = StaticBackground,
    Images = ImageLibrary,
    AllowUserChange = true,
    Fit = "Crop",
    Blur = 0,
    Dim = 0.25,
    Resolution = 32,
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
