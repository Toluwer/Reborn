# Widgets

[All guides](README.md) | [Full example](../examples/widgets.luau)

Use a widget for a small panel that stays available while the main window is closed. Add controls directly to the widget.

```luau
local widget = Reborn:CreateWidget({
    Id = "Playback",
    Title = "Playback",
    Position = Vector2.new(24, 80),
    Width = 280,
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
| `SetTheme("Teal")` | Change this widget's theme |
| `SetBackground(options)` | Give the widget its own background |
| `SaveConfig("default")` | Save flagged controls |
| `LoadConfig("default", true)` | Restore controls and run their callbacks |
| `AddCleanup(fn)` | Register work to run when the widget is removed |
| `Destroy()` | Remove the widget |

Set `Resizable = false` to hide the resize handle. Use different IDs for widgets with separate [profiles](configuration.md).
