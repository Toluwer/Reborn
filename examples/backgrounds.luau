local Reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local StaticBackground = "Yosemite"

local Window = Reborn:CreateWindow({
    Title = "Background demonstration",
    Size = Vector2.new(620, 450),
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
local Status = Library:Paragraph("")
local Background = Library:Background({
    Text = "Background",
    Source = StaticBackground,
    AllowUserChange = true,
    Fit = "Crop",
    Blur = 0,
    Dim = 0.25,
    Callback = function(source)
        if source == nil then
            Status:Set("Background cleared.")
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
        AllowUserChange = true,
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
