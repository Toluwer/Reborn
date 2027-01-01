local themeModule = require(script.Theme)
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
local createWindowChrome = require(script.WindowChrome)
local createWindowTabs = require(script.WindowTabs)
local createWindow = require(script.Window)

local createKeyVerifier = require(script.KeyVerifier)
local addKeyWindow = require(script.KeyWindow)
local components = {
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

local reborn = {
    Version = "0.16.13",
    NotificationsEnabled = true,
    Options = {},
    Toggles = {},
    _windows = {},
    _widgets = {},
    _configs = {},
}

local core = createCore(themeModule, createAnimation, createFade)

function reborn:Unload()
    for _, fn in ipairs(self._cleanup or {}) do
        core.runCleanup(fn)
    end
    self._cleanup = nil
    for _, widget in ipairs(table.clone(self._widgets)) do
        core.runCleanup(widget.Destroy, widget)
    end
    table.clear(self._widgets)
    for i = #self._windows, 1, -1 do
        local window = self._windows[i]
        core.runCleanup(window.Destroy, window)
    end
    self._windows = {}
    if self._toastGui then
        core.runCleanup(self._toastGui.Destroy, self._toastGui)
        self._toastGui = nil
        self._toastLayer = nil
    end
end

reborn.Destroy = reborn.Unload

components.Media.Photos = components.Photos
reborn.Theme = themeModule.Default
reborn.Themes = themeModule.Presets
reborn.ThemeNames = themeModule.Names
reborn.KeyVerifier = createKeyVerifier(core.HttpService, components.Media.Runtime)
components.KeyVerifier = reborn.KeyVerifier
local icons = createIcons(core)
local notifications = createNotifications(reborn, core, themeModule, icons)
createWindow(
    reborn,
    core,
    themeModule,
    icons,
    notifications,
    components,
    attachConfig,
    createNavigation,
    createPopovers,
    createLifecycle,
    createInput,
    createComponentContext,
    bindKeybinds,
    createTooltip,
    createPillLayout,
    createWindowTabs,
    createWindowChrome
)
createWidget(
    reborn,
    core,
    themeModule,
    icons,
    notifications,
    components,
    attachConfig,
    createPopovers,
    createLifecycle,
    createInput,
    createComponentContext,
    bindKeybinds,
    createTooltip
)

components.LibraryTools(reborn, core, icons)
addKeyWindow(reborn, themeModule)

return reborn
