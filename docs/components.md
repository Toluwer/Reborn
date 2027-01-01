# Controls

[All guides](README.md) | [Options](control-options.md) | [Methods](api.md#controls) | [Working example](../examples/basic.luau)

A section owns its controls. Give a control a unique name when you need to find it later or save its value in a profile.

```luau
local window = reborn:CreateWindow({ Title = "Audio" })
local tab = window:Tab("Mixer", "sliders-horizontal")
local output = tab:Section("Output")

local enabled = output:Toggle("enabled", {
    Text = "Sound",
    Value = true,
})
```

Here `"enabled"` is the flag and `"Sound"` is the label. `window:GetControl("enabled")` returns the toggle. You can also set `Flag` inside the options table.

## Values and events

```luau
local status = output:Label("Sound on")
local stop = enabled:OnChanged(function(value)
    status:Set(value and "Sound on" or "Muted")
end)

enabled:Set(false, true)
enabled:Set(true, true)
```

For toggles, sliders, inputs and dropdowns, `Set(value)` updates the control silently. `Set(value, true)` also runs its callback. Call `stop()` to remove the listener above.

| Method | Use |
| --- | --- |
| `Observe(fn)` | Watch updates, including silent writes. The function receives the control. |
| `OnClick(fn)` | Listen for a button press or key action |
| `SetDisabled(true)` | Leave the control visible and block input |
| `SetVisible(false)` | Hide the row |
| `SetTooltip(text)` | Change the hover text |
| `Destroy()` | Remove the control and its connections |

## Sliders and progress bars

```luau
local mix = output:DependencyBox():SetupDependencies({ { enabled, true } })
local meter = mix:ProgressBar({ Text = "Level", Value = 60 })
local volume = mix:Slider("volume", {
    Text = "Volume",
    Min = 0,
    Max = 100,
    Step = 5,
    Value = 60,
    Suffix = "%",
    Callback = function(value)
        meter:Set(value)
    end,
})
```

The group appears when Sound is on. Every dependency must match. For a multi-select dropdown, a match means the requested value is selected.

Use `Step` for fixed intervals or `Rounding` for decimal places. Right-click a slider to type a value. Set `Editable = false` to turn that off. Both controls support `SetRange(min, max)`. On a progress bar, the second argument to `Set` controls animation.

## Buttons and rows

```luau
local row = output:Row()
row:Button("Mute", function()
    enabled:Set(false, true)
end)
row:Button({
    Text = "Reset",
    DoubleClick = true,
    ConfirmText = "Reset volume?",
    Callback = function()
        enabled:Set(true, true)
        volume:Set(60, true)
    end,
})
```

Use `Primary = true` for the main action. `Checkbox` accepts the same boolean value as `Toggle`. Use `output:Divider("Playback")` to separate related controls.

## Text input

```luau
local input = output:Input("preset", {
    Text = "Preset",
    Placeholder = "Name",
    MaxLength = 24,
    AllowEmpty = false,
    Finished = true,
    Callback = function(text, enterPressed)
        if enterPressed then status:Set(text) end
    end,
})
```

`Finished = true` commits on Enter. For live filtering, use `Live = true` with `Debounce = 0.2` instead. `Numeric = true` checks the input, but the callback still receives text. Read the committed value from `input.Text`.

## Dropdowns

```luau
local tracks = output:Dropdown("tracks", {
    Text = "Tracks",
    Options = {
        "Music", "Dialogue",
        reborn:DropdownDivider("Effects"),
        "Ambience", "Footsteps", "UI",
    },
    Multi = true,
    Value = { "Music", "Dialogue" },
    DisabledValues = { "UI" },
    Searchable = true,
    MaxVisibleDropdownItems = 5,
    DragSelect = true,
    Callback = function(values)
        status:Set(table.concat(values, ", "))
    end,
})
```

Single selection returns one value. Multi-selection returns an array in list order. `AllowNull = true` lets a user clear a single choice. To populate a live list, use `SpecialType = "Player"` or `"Team"`.

| Method | Result |
| --- | --- |
| `tracks:SetOptions(values)` | Replace the list and keep selections that still exist |
| `tracks:AddValues(values)` | Add unique choices |
| `tracks:SetDisabledValues(values)` | Replace the disabled choices |
| `tracks:GetActiveValues()` | Read the current selection |
| `tracks:Open()` and `tracks:Search("foot")` | Open and filter the list |
| `tracks:Close()` | Close the menu |

Search ranks exact matches first, then prefixes and partial matches. Empty groups disappear. Disabled items move to the end of their group unless `KeepDisabledValuePosition` is true.

## Color pickers

```luau
local tint = output:ColorPicker("tint", {
    Text = "Meter color",
    Value = window.Theme.Accent,
    Transparency = 0,
    Callback = function(hex, color, transparency)
        meter:SetColor(color:Lerp(window.Theme.Overlay, transparency))
    end,
})
```

Read `tint.Hex`, `tint.Value` and `tint.Transparency` for the hex string, Color3 and transparency. Use `SetValueRGB(color, transparency)` or `SetHSV(h, s, v, true)`. Attach a compact swatch with `status:AddColorPicker({ Value = window.Theme.Text })`.

## Keyboard and touch

```luau
output:Keybind("solo", {
    Text = "Solo",
    Value = "F",
    Mode = "Hold",
    MobileButton = true,
    MobileLabel = "Solo",
    Callback = function(held)
        status:Set(held and "Solo" or "Full mix")
    end,
})
```

| Mode | Callback |
| --- | --- |
| `Always` | Runs on each press |
| `Hold` | Receives true on press and false on release |
| `Toggle` | Receives the new on or off state after each press |

`MobileButton` adds a touch button only in Mobile mode. Use `SetMobileButton(false)` to remove it. For combinations, set `Modifiers = true` and use a value such as `"LeftControl+K"`.

To bind an existing toggle, use `enabled:AddKeyPicker({ Value = "M", SyncToggleState = true })`. To put extra options behind a gear button, add controls to `enabled:AddSettings()`.

[Touch example](../examples/mobile-actions.luau) | [Images and video](appearance.md#media-controls) | [Profiles](configuration.md)
