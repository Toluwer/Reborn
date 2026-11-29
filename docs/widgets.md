# Widgets

[Documentation](README.md) · [Windows](windows.md) · [Components](components.md)

Widgets are independent floating panels. Add components directly to the returned widget, without creating a tab or section. A widget calculates its height from its contents and scrolls when the available height is exceeded.

## CreateWidget

```lua
local Controls = Reborn:CreateWidget({
    Title = "Controls",
    Id = "controls",
    Width = 260,
    Position = Vector2.new(24, 80),
})

local Enabled = Controls:Toggle({
    Text = "Enabled",
    Value = true,
    Flag = "enabled",
})
```

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | "Widget" | Header title. |
| `Id` | string | Initial title | Stable identifier for configuration profiles. |
| `Width` | number | 260 | Requested width in pixels. |
| `MinWidth` | number | 180 | Minimum width, subject to viewport limits. |
| `MaxWidth` | number | 420 | Maximum width. |
| `MaxHeight` | number | 380 | Height limit before scrolling. |
| `Position` | Vector2 | Staggered position | Initial upper-left screen coordinates. |
| `Resizable` | boolean | true | Show the manual resize handle. |
| `Theme` | table | Default theme | Per-widget color overrides. |
| `Parent` | Instance | Resolved by library | Optional GUI parent. |
| `OnClose` | function(widget) | nil | Callback invoked during teardown. |

Widths are clamped to the configured range and viewport. The configured maximum width cannot be less than 180; the minimum is clamped between 120 and the maximum. The height limit includes the header. Setting `Resizable = false` disables the manual handle, not the `SetWidth` method.

## Multiple widgets

```lua
local Controls = Reborn:CreateWidget({
    Title = "Controls",
    Id = "controls",
    Position = Vector2.new(24, 80),
})

local Status = Reborn:CreateWidget({
    Title = "Status",
    Id = "status",
    Position = Vector2.new(300, 80),
})

local Message = Status:Paragraph("Ready")

Controls:Button("Refresh", function()
    Message:Set("Updated")
end)
```

Each widget owns its own layout, components and input connections. Widgets can coexist with regular windows. Use distinct IDs for independent profiles. Positioning is not automatically persisted by the configuration API.

Avoid referencing components of a widget after it has closed. If two widgets communicate, make their callbacks account for either widget being destroyed.

## Widget methods

| Method | Description |
| --- | --- |
| `SetCollapsed(boolean)` | Collapse or expand the body. |
| `ToggleCollapsed()` | Reverse the collapsed state. |
| `Minimize()` | Collapse into the header. |
| `SetVisible(boolean)` | Show or hide the entire GUI without destroying it. |
| `SetTitle(text)` | Update the header title. |
| `SetPosition(Vector2)` | Set screen position, constrained to the viewport. |
| `SetWidth(number)` | Resize within the configured limits. |
| `Notify(config)` | Display a widget-owned notification. |
| `AddCleanup(function)` | Register an external cleanup callback. |
| `Close()` | Stop widget functionality, animate dismissal, and destroy its GUI. |
| `Destroy()` | Immediately destroy the widget without a closing animation. |

All 12 component constructors and the six [configuration methods](configuration.md) are available directly on the widget. `Widget:Toggle(config)` creates a toggle component; it does not collapse the panel. Use `ToggleCollapsed()` for that operation.

The returned object exposes `Title`, `Theme` and `Gui`.

## Visibility and lifecycle

| State | Header | Body | Component state |
| --- | --- | --- | --- |
| Expanded | Visible | Visible | Retained |
| Collapsed | Visible | Hidden | Retained |
| Hidden | Hidden | Hidden | Retained |
| Closed | Removed | Removed | Destroyed |

Collapsing and hiding do not stop external tasks or disable global keybind callbacks. Closing a widget does not prompt for confirmation and does not destroy other widgets.

## Cleanup

Reborn disconnects its own input and lifecycle connections when a widget closes. It cannot automatically identify connections, tasks or other objects created by application code. Register their cleanup explicitly.

```lua
local Clock = Reborn:CreateWidget({
    Title = "Clock",
    Width = 220,
    Resizable = false,
})

local Time = Clock:Paragraph(os.date("%H:%M:%S"))

local elapsed = 0
local connection = game:GetService("RunService").Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed >= 1 then
        elapsed = 0
        Time:Set(os.date("%H:%M:%S"))
    end
end)

Clock:AddCleanup(function()
    connection:Disconnect()
end)
```

Cleanup functions are called in reverse registration order. The optional `OnClose(widget)` callback runs afterward. Both are protected calls; an error in one cleanup function does not stop the rest. If cleanup is registered after teardown has started, it runs immediately.

## Profiles

```lua
Controls:SaveConfig("default")
Controls:LoadConfig("default")
```

A widget's profile directory is based on `Widget-` followed by its `Id` or initial title. Changing the title later does not rename the directory.

[Full multiple-widget example](../examples/widgets.luau)
