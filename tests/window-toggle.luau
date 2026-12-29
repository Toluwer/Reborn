local fs = require("@lune/fs")
local Enum = require("@lune/roblox").Enum
local function loadModule(name)
    return assert(loadstring("local Enum = ...\n" .. fs.readFile("lib/" .. name .. ".luau")))(Enum)
end
local createInput = loadModule("InputRouter")
local bind = loadModule("Keybinds")
local source = fs.readFile("lib/WindowTools.luau")
local start = assert(source:find("    local key = config.ToggleKeybind", 1, true))
local install = assert(loadstring("local window, ctx, config, game, Enum = ...\nlocal state=ctx.state\ndo\n" .. source:sub(start)))
local function setup(config)
    local input = { InputBegan = {} }
    function input:GetFocusedTextBox() return self.focused end
    local menu = { MenuIsOpen = false }
    local state = { keybinds = {} }
    local send
    local router = createInput(input, function(event, fn)
        if event == input.InputBegan then send = fn end
    end)
    bind({keyDisplayName = tostring}, state, router, {})
    local window = { count = 0 }
    function window:Toggle() self.count += 1 end
    install(window, { input = router, state = state, UserInputService = input }, config, {
        GetService = function() return menu end,
    }, Enum)
    local function press(key, processed, expected)
        send({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode[key] }, processed)
        assert(window.count == expected, key .. " toggled " .. window.count .. " times")
    end
    return press, window, input, state, menu, router
end
local press, window, input, state, menu, router = setup({ ToggleKey = "Right Shift" })
press("LeftShift", false, 0)
press("RightShift", true, 1)
press("RightShift", false, 2)
input.focused = {}
press("RightShift", false, 2)
input.focused = nil
menu.MenuIsOpen = true
press("RightShift", true, 2)
menu.MenuIsOpen = false
state.listening = { _commit = function() state.listening = nil end }
press("RightShift", false, 2)
assert(not state.listening)
window.ToggleKey = "left shift"
press("LeftShift", true, 3)
router.Destroy()
press("LeftShift", false, 3)
local modern = setup({ ToggleKey = "Right Shift", ToggleKeybind = Enum.KeyCode.LeftShift })
modern("RightShift", false, 0)
modern("LeftShift", false, 1)
local key = setup({ ToggleKeybind = "K" })
key("K", true, 0)
key("K", false, 1)
local custom = setup({ ToggleKeybind = false, ToggleKey = "K" })
custom("K", false, 0)
print("Window key checks passed")
