local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local StaticBackground = "Yosemite"

local window = reborn:CreateWindow({
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
    Title = "Background demonstration",
    Size = Vector2.new(620, 450),
    Background = {
        Source = StaticBackground,
        Fit = "Crop",
        Blur = 0,
        Dim = 0.25,
    },
})

local Appearance = window:Tab("Appearance", "image")
Appearance:SetColumns(2)

local Library = Appearance:Section("Background library")
local Status = Library:Paragraph("Yosemite")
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

local WidgetDemo = window:Tab("Widget example", "panels-top-left")
local WidgetSection = WidgetDemo:Section("Independent background")
local DemoWidget

WidgetSection:Button("Open background widget", function()
    if DemoWidget then
        DemoWidget:Destroy()
        DemoWidget = nil
    end
    local widget = reborn:CreateWidget({
        Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
        Title = "Background preview",
        Width = 290,
        Background = {
            Source = StaticBackground,
            Dim = 0.25,
            Fit = "Crop",
        },
    })
    DemoWidget = widget
    widget:Background({
        Text = "Widget background",
        Source = StaticBackground,
        AllowUserChange = true,
        Dim = 0.25,
    })
    widget:Button("Close widget", function()
        widget:Destroy()
        if DemoWidget == widget then
            DemoWidget = nil
        end
    end)
end)

WidgetSection:Button("Close background widget", function()
    if DemoWidget then
        DemoWidget:Destroy()
        DemoWidget = nil
    end
end)

return window
