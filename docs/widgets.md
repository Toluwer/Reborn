# Widgets

[All guides](README.md) | [Full example](../examples/widgets.luau)

Use a widget for a small panel that stays available while the main window is closed. Add controls directly to the widget.

```luau
local widget = reborn:CreateWidget({
    Id = "Playback",
    Title = "Playback",
    Position = Vector2.new(24, 80),
    Width = 220,
    Height = "Auto",
    MaxHeight = 320,
})

local state = widget:Paragraph("Playing")
local playing = widget:Toggle("playing", {
    Text = "Play",
    Value = true,
    Callback = function(value)
        state:Set(value and "Playing" or "Paused")
    end,
})

widget:Keybind({
    Text = "Collapse",
    Value = "K",
    Callback = function()
        widget:ToggleCollapsed()
    end,
})
```

| Method | Effect |
| --- | --- |
| `SetCollapsed(true)` | Fold the panel into the title bar |
| `SetVisible(false)` | Hide the whole widget |
| `SetPosition(Vector2.new(40, 120))` | Move the widget |
| `SetWidth(320)` | Resize within the configured limits |
| `SetHeight(240)` | Set the expanded widget height within its limits |
| `SetHeight("Auto")` | Fit the height to the controls |
| `SetTheme("Teal")` | Change this widget's theme |
| `SetBackground(options)` | Give the widget its own background |
| `SaveConfig("default")` | Save flagged controls |
| `LoadConfig("default", true)` | Restore controls and run their callbacks |
| `AddCleanup(fn)` | Register work to run when the widget is removed |
| `Destroy()` | Remove the widget |

Drag the bottom right corner to resize. Use different IDs for widgets with separate [profiles](configuration.md).

## Options

| Option | Contract |
| --- | --- |
| `Id` | Stable profile namespace |
| `Title` | Header text |
| `Position` | Vector2 in pixels |
| `Width` | Initial width. Default 290 |
| `MinWidth` | Minimum width. Default 180, allowed down to 120 |
| `MaxWidth` | Maximum width, capped at 420 |
| `Height` | Fixed expanded height or `Auto`. Default Auto |
| `MaxHeight` | Maximum expanded height, capped at 420 |
| `Theme`, `Background`, `Config`, `Parent` | Same purpose as the window options |
| `OnClose` | Called with the widget during teardown |

Widgets accept controls directly and share [control options](control-options.md), [profiles](configuration.md), ThemeSection and theme management. Additional methods are `SetTitle`, `Notify`, `Minimize`, `ToggleCollapsed` and `Close`. Close fades out and destroys the widget. Destroy removes it immediately. SetVisible only hides it and keeps its controls alive.

Read `widget.Gui`, `widget.Theme`, `widget.Controls`, `widget.Toggles`, `widget.Config` and `widget.ThemeManager`. Widgets with the same Id use the same profile namespace, so give separate widgets different IDs.
