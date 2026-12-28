local Reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local window = Reborn:CreateWindow({
    Title = "Reborn",
    Size = Vector2.new(700, 490),
    Footer = "Controls",
    ToggleKeybind = "RightShift",
    AutoScale = true,
    GlobalSearch = true,
    EnableSidebarResize = true,
    EnableCompacting = true,
    Snapping = true,
    Config = { Id = "Controls", AutoSave = true, Order = { "enabled", "brightness" } },
})

local main = window:Tab("Controls", "sliders-horizontal")
main:SetColumns(2)
local general = main:Section("General")
local enabled = general:Toggle("enabled", { Text = "Enabled", Value = true, Tooltip = "Show display options" })
enabled:AddKeyPicker("shortcut", { Text = "Enabled", Value = "E", SyncToggleState = true })
local settings = enabled:AddSettings()
settings:Checkbox("notify", { Text = "Notifications", Value = true, Callback = function(value)
    Reborn.NotificationsEnabled = value
end })
general:Input("nickname", { Text = "Name", MaxLength = 24, Placeholder = "Nickname" })
general:Input("count", { Text = "Count", Numeric = true, AllowEmpty = false, Value = "10" })
general:Divider("Selection")
general:Dropdown("mode", {
    Text = "Mode", Options = { "Standard", "Precise", "Automatic" },
    DisabledValues = { "Automatic" }, AllowNull = true,
})
general:Dropdown("days", {
    Text = "Days", Multi = true, Searchable = true, DragSelect = true,
    Options = { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday",
        Reborn:DropdownDivider("Weekend"), "Saturday", "Sunday" },
})
general:Dropdown({ Text = "Player", SpecialType = "Player", Searchable = true, AllowNull = true })
general:Dropdown({ Text = "Team", SpecialType = "Team", AllowNull = true })

local display = main:Section({ Name = "Display", Icon = "sun" })
local controls = display:DependencyBox():SetupDependencies({ { enabled, true } })
local meter = controls:ProgressBar({ Text = "Brightness", Value = 65 })
local brightness = controls:Slider("brightness", {
    Text = "Brightness", Value = 65, Rounding = 1, Suffix = "%", Tooltip = "Right-click to type a value",
    Callback = function(value) meter:Set(value) end,
})
controls:ColorPicker("highlight", { Text = "Highlight", Value = "#2C67C5", Transparency = 0.2 })
local status = controls:Label("Preview")
status:AddColorPicker("caption", { Value = "#FFFFFF", Callback = function(_, color)
    status.Label.TextColor3 = color
end })
local action = display:Keybind("action", {
    Text = "Preview", Value = "LeftControl+K", Modifiers = true, Modes = { "Always", "Hold", "Toggle" },
    MobileButton = true, MobileLabel = "Preview", Callback = function() window:Notify("Preview", "Action triggered") end,
})
local actions = display:Row()
actions:Button("Reset", function()
    enabled:Set(true)
    brightness:Set(65, true)
    action:Set("LeftControl+K", true)
end)
actions:Button("Save", function()
    local ok, why = window:SaveConfig()
    window:Notify(ok and "Saved" or "Save failed", ok and window.Config:Current() or tostring(why))
end)
display:Button("Pop out", function() display:TogglePoppedOut() end)
local menu = window:ContextMenu(status.Label)
menu:Button("Reset color", function() window:GetControl("caption"):Set("#FFFFFF", true) menu:Close() end)

local media = window:Tab("Media", "image")
local scene = media:AddLeftGroupbox("3D preview")
local sample = Instance.new("Part")
sample.Size, sample.Color = Vector3.new(3, 2, 1), window.Theme.Accent
local viewport = scene:Viewport({ Object = sample, Height = 185, Interactive = true })
sample:Destroy()
scene:Slider({ Text = "Rotation", Max = 360, Value = 30, Callback = function(yaw) viewport:SetRotation(yaw, -12) end })
scene:Button("Center", function() viewport:Focus() viewport:SetZoom(1) end)
scene:Custom({ Height = 28, Build = function(frame)
    frame.BackgroundTransparency = 0
    Reborn:AddToRegistry(frame, { BackgroundColor3 = "Accent" })
end })
local files = media:AddRightTabbox("Preview")
local images = files:AddTab("Image")
local image = images:Image({ Image = "rbxasset://textures/ui/GuiImagePlaceholder.png", Height = 160 })
images:Input({ Text = "Image", Placeholder = "Asset or path", Callback = function(value) image:SetImage(value) end })
local movies = files:AddTab("Video")
local video = movies:Video({ Looped = true, Height = 160, Volume = 0 })
movies:Input({ Text = "Video", Placeholder = "Asset or path", Callback = function(value) video:SetVideo(value) end })
local playback = movies:Row()
playback:Button("Play", function() video:Play() end)
playback:Button("Pause", function() video:Pause() end)
movies:Slider({ Text = "Volume", Value = 0, Suffix = "%", Callback = function(value) video:SetVolume(value / 100) end })

local tools = window:Tab("Window", "panels-top-left")
local popups = tools:AddLeftGroupbox("Messages")
popups:Button("Open dialog", function()
    local dialog = window:Dialog({
        Title = "Reset brightness?", Description = "This sets brightness to 65%.",
        FooterButtons = {
            Cancel = { Title = "Cancel", Order = 1 },
            Reset = { Title = "Reset", Order = 2, WaitTime = 1, Variant = "Destructive",
                Callback = function() brightness:Set(65, true) end },
        },
    })
    dialog:Checkbox({ Text = "Enable display", Value = enabled.Value, Callback = function(v) enabled:Set(v, true) end })
end)
popups:Button("Loading preview", function()
    local loading = window:CreateLoading({ Title = "Preview", TotalSteps = 3, ShowSidebar = true })
    loading.Sidebar:Button("Close", function() loading:Destroy() end)
    for step = 1, 3 do
        if loading.Destroyed then return end
        loading:SetMessage("Step " .. step)
        loading:SetCurrentStep(step)
        task.wait(0.5)
    end
    if loading.Destroyed then return end
    loading:ShowErrorPage("Example error", {
        { Title = "Retry", Callback = function() loading:Continue() end },
        { Title = "Close", Callback = function() loading:Destroy() end },
    })
end)
popups:Button("Notification", function()
    local notice = window:Notify({ Title = "Progress", Steps = 3, Persist = true })
    if not notice then return end
    for i = 1, 3 do
        notice:ChangeStep(i)
        notice:ChangeDescription(i .. " of 3")
        task.wait(0.5)
    end
    notice:Destroy()
end)
popups:Button({ Text = "Clear autoload", DoubleClick = true, Callback = function()
    window.Config:DeleteAutoLoadConfig()
end })
local view = tools:AddRightGroupbox("Layout")
local keys, button
view:Toggle("watermark", { Text = "Watermark", Callback = function(v)
    if v then window:SetWatermark("Reborn") end
    window:SetWatermarkVisibility(v)
end })
view:Toggle("keys", { Text = "Keybinds", Callback = function(v)
    keys = keys or window:KeybindMenu()
    keys:SetVisible(v)
end })
view:Toggle("floating", { Text = "Floating button", Callback = function(v)
    button = button or window:DraggableImageButton("panel-left", 18, function() window:Toggle() end)
    button:SetVisible(v)
end })
view:Toggle({ Text = "Custom cursor", Callback = function(v) window.Cursor:SetEnabled(v) end })
view:Toggle({ Text = "Compact sidebar", Callback = function(v) window:SetCompact(v) end })
view:Slider({ Text = "Scale", Min = 75, Max = 125, Value = 100, Suffix = "%", Callback = function(v) window:SetDPIScale(v) end })
view:Dropdown({ Text = "Alerts", Options = { "Right", "Left" }, Callback = function(v) window:SetNotifySide(v) end })

local extras = window:AddKeyTab("Access", "key")
extras:UpdateWarningBox({ Title = "Demo", Text = "Use 1234 to test the key box." })
extras:AddKeyBox({ Title = "Access", Callback = function(value) window:Notify(value == "1234" and "Accepted" or "Invalid key") end })
window:Appearance("Controls")
local preferences = window:Tab("Settings", "settings")
preferences:SetColumns(2)
window:ConfigSection(preferences)
window:ThemeSection(preferences)
window:LoadAutoloadConfig()
return window
