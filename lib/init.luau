local Theme = require(script.Theme)
local createAnimation = require(script.Animation)
local createFade = require(script.Fade)
local createCore = require(script.Core)
local createIcons = require(script.Icons)
local createNotifications = require(script.Notifications)
local attachConfig = require(script.Config)
local createNavigation = require(script.Navigation)
local createPopovers = require(script.Popovers)
local createLifecycle = require(script.Lifecycle)
local createInput = require(script.InputRouter)
local createComponentContext = require(script.ComponentContext)
local bindKeybinds = require(script.Keybinds)
local createTooltip = require(script.Tooltip)
local createWidget = require(script.Widget)
local createPillLayout = require(script.PillLayout)
local createWindow = require(script.Window)

local createKeyVerifier = require(script.KeyVerifier)
local addKeyWindow = require(script.KeyWindow)
local Components = {
    DeviceSelector = require(script.DeviceSelector),
    TitleIcon = require(script.TitleIcon),
    KeyBox = require(script.Components.KeyBox),
    ProviderCards = require(script.Components.ProviderCards),
    ProviderIcons = require(script.ProviderIcons),
    ProfileStore = require(script.ProfileStore),
    ProfilePanel = require(script.Components.ProfilePanel),
    Appearance = require(script.Components.Appearance),
    Controls = require(script.Components.Controls),
    Groups = require(script.Components.Groups),
    MediaControls = require(script.Components.MediaControls),
    ThemeManager = require(script.ThemeManager),
    Panels = require(script.Panels),
    Dialogs = require(script.Dialogs),
    WindowTools = require(script.WindowTools),
    NavigationTools = require(script.NavigationTools),
    Cursor = require(script.Cursor),
    LibraryTools = require(script.LibraryTools),
    Media = require(script.Media),
    Photos = require(script.Photos),
    GifDecoder = require(script.GifDecoder),
    ImageDecoder = require(script.ImageDecoder),
    Background = require(script.Components.Background),
    BackgroundSampler = require(script.BackgroundSampler),
    ThemeLens = require(script.Components.ThemeLens),
    ThemePicker = require(script.Components.ThemePicker),
    Toggle = require(script.Components.Toggle),
    ProgressBar = require(script.Components.ProgressBar),
    Slider = require(script.Components.Slider),
    DropdownModel = require(script.Components.DropdownModel),
    DropdownRows = require(script.Components.DropdownRows),
    Dropdown = require(script.Components.Dropdown),
    Keybind = require(script.Components.Keybind),
    ColorPicker = require(script.Components.ColorPicker),
    Input = require(script.Components.Input),
    Button = require(script.Components.Button),
    Paragraph = require(script.Components.Paragraph),
    Image = require(script.Components.Image),
    Row = require(script.Components.Row),
}

local Reborn = {
    Version = "0.16.12",
    NotificationsEnabled = true,
    Options = {},
    Toggles = {},
    _windows = {},
    _widgets = {},
    _configs = {},
}

Components.Media.Photos = Components.Photos
Reborn.Theme = Theme.Default
Reborn.Themes = Theme.Presets
Reborn.ThemeNames = Theme.Names
local Core = createCore(Theme, createAnimation, createFade)
Reborn.KeyVerifier = createKeyVerifier(Core.HttpService, Components.Media.Runtime)
Components.KeyVerifier = Reborn.KeyVerifier
local Icons = createIcons(Core)
local Notifications = createNotifications(Reborn, Core, Theme, Icons)
createWindow(Reborn, Core, Theme, Icons, Notifications, Components, attachConfig, createNavigation, createPopovers, createLifecycle, createInput, createComponentContext, bindKeybinds, createTooltip, createPillLayout)
createWidget(Reborn, Core, Theme, Icons, Notifications, Components, attachConfig, createPopovers, createLifecycle, createInput, createComponentContext, bindKeybinds, createTooltip)

Components.LibraryTools(Reborn, Core, Icons)
addKeyWindow(Reborn, Theme)

function Reborn:Unload()
    for _, fn in ipairs(self._cleanup or {}) do pcall(fn) end
    self._cleanup = nil
    for _, widget in ipairs(table.clone(self._widgets)) do
        pcall(function() widget:Destroy() end)
    end
    table.clear(self._widgets)
    for i = #self._windows, 1, -1 do
        pcall(function() self._windows[i]:Destroy() end)
    end
    self._windows = {}
    if self._toastGui then
        pcall(function() self._toastGui:Destroy() end)
        self._toastGui = nil
        self._toastLayer = nil
    end
end

Reborn.Destroy = Reborn.Unload

return Reborn
