local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local task = require("@lune/task")
local environment = { task = task }
setmetatable(environment, {
    __index = function(_, name)
        return roblox[name] or getfenv()[name]
    end,
})
local chunk = assert(loadstring(fs.readFile("lib/WindowTabs.luau")))
setfenv(chunk, environment)
local createTabs = chunk()
local Enum, Vector2, UDim2, UDim = roblox.Enum, roblox.Vector2, roblox.UDim2, roblox.UDim
local signals, callbacks = {}, {}
local function signal(name)
    signals[name] = signals[name] or {}
    return signals[name]
end
local function object(name, values)
    values = values or {}
    function values:GetPropertyChangedSignal(property)
        return signal(name .. property)
    end
    return values
end
local function connect(event, fn)
    callbacks[event] = callbacks[event] or {}
    table.insert(callbacks[event], fn)
end
local function send(event, input)
    for _, callback in ipairs(callbacks[event] or {}) do
        callback(input)
    end
end
local input = { InputChanged = {}, InputEnded = {}, WindowFocusReleased = {} }
local state = { deviceMode = "mobile", scale = 1, tabs = {} }
for index = 1, 3 do
    local tab = { Name = "Tab " .. index, _mobileWidth = 100 }
    tab.Button = {
        Parent = true,
        Visible = true,
        AbsoluteSize = Vector2.new(100, 40),
        AbsolutePosition = Vector2.new((index - 1) * 100, 0),
        Position = UDim2.fromOffset((index - 1) * 100, 0),
        Size = UDim2.fromOffset(100, 40),
    }
    function tab._setActive(value)
        tab.active = value
    end
    function tab:Select()
        state.activeTab = self
        state.onTabSelected(self)
    end
    function tab:UpdateTabInfo() end
    state.tabs[index] = tab
end
state.activeTab = state.tabs[1]
local elements = {
    bodyGroup = {},
    content = {},
    header = {},
    mobileHolder = {},
    mobileTitle = { Text = "Test", TextSize = 16 },
    mobileHeader = object("header"),
    sidebarDivider = {},
    segmentIndicator = { Visible = false },
    sidebar = object("sidebar", { AbsoluteSize = Vector2.new(160, 400) }),
    tabScroller = object("scroll", {
        CanvasPosition = Vector2.zero,
        AbsolutePosition = Vector2.zero,
        AbsoluteSize = Vector2.new(400, 48),
        Size = UDim2.fromOffset(400, 48),
        CanvasSize = UDim2.fromOffset(308, 0),
    }),
    tabsHolder = {
        Position = UDim2.fromOffset(4, 4),
        AbsolutePosition = Vector2.zero,
        AbsoluteSize = Vector2.new(300, 40),
    },
    tabLayout = object("layout", { Padding = UDim.new(), AbsoluteContentSize = Vector2.new(300, 114) }),
    tabTop = 40,
    tabBottom = 30,
}
local window = {}
local core = {
    UserInputService = input,
    rnd = math.round,
    clamp = math.clamp,
    killTween = function() end,
    measureText = function()
        return 40
    end,
    tween = function(target, _, properties)
        for key, value in pairs(properties) do
            target[key] = value
        end
    end,
}
local controller = createTabs(core, { Fonts = {}, Geometry = { TabH = 38 } }, state, {}, elements, connect, function()
    return window
end, function()
    return 620
end)
controller.BindNavigation()
send(elements.tabScroller:GetPropertyChangedSignal("CanvasPosition"))
assert(elements.segmentIndicator.Visible)
local pressed = { UserInputType = Enum.UserInputType.MouseButton1, Position = Vector2.new(54, 10) }
state.onMobileSegmentPress(state.activeTab, pressed)
send(input.InputChanged, { UserInputType = Enum.UserInputType.MouseMovement, Position = Vector2.new(260, 10) })
assert(state.mobileSegmentDragging and state.tabs[3].active)
send(input.InputEnded, pressed)
assert(state.activeTab == state.tabs[3] and window.ActiveTab == state.tabs[3] and not state.mobileSegmentDragging)
task.wait(0.12)
assert(not state.mobileSuppressTabActivation)
local touch = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(254, 10) }
state.onMobileSegmentPress(state.activeTab, touch)
touch.Position = Vector2.new(150, 10)
send(input.InputChanged, touch)
assert(state.mobileSegmentDragging)
send(input.WindowFocusReleased)
assert(not state.mobileSegmentDragging and state.tabs[3].active)
state.deviceMode = "desktop"
controller.UpdateCanvas()
assert(not elements.tabScroller.ScrollingEnabled and elements.tabScroller.Size.Y.Offset == 330)
controller.Destroy()
state.destroyed = true
task.wait()
print("Window tab layout, mouse drag, touch drag, focus release and cleanup checks passed")
