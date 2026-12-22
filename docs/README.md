# Documentation

[Repository](../README.md)

Reborn exposes two interfaces: a tabbed window for grouped controls and a widget for a compact, independent set of controls. Both return objects to which components can be added.

## Loading the library

Load the standalone build at `src/Reborn.luau` once per script. The following example assumes a runtime that supports HTTP retrieval and Luau source execution.

```lua
local Reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()
```

The modular source is available under [lib](../lib). The standalone build contains the modules and does not require the modular files at runtime.

The current source reports `Reborn.Version == "0.9.9"`. For a reproducible deployment, replace `main` in the source URL with a tested commit SHA. Loading from `main` follows repository updates.

## Choosing an interface

| | Window | Widget |
| --- | --- | --- |
| Creation | `Reborn:CreateWindow(config)` | `Reborn:CreateWidget(config)` |
| Layout | Tabs and sections | Direct vertical component list |
| Height | Fixed, resizable window | Automatic, with scrolling at the height limit |
| Minimize | Centered pill | Collapsed header |
| Close button | Confirmation, then destruction | No confirmation |
| Configuration | Per initial title | Per ID or initial title |

## API conventions

The examples below assume that `Reborn` has already been loaded. Component constructors belong to a section or widget:

```lua
local Window = Reborn:CreateWindow({ Title = "Controls" })
local Section = Window:Tab("Main"):Section("General")

local Toggle = Section:Toggle({
    Text = "Enabled",
    Value = true,
})
```

The same constructor can be used directly on a widget:

```lua
local Widget = Reborn:CreateWidget({ Title = "Controls" })

local Toggle = Widget:Toggle({
    Text = "Enabled",
    Value = true,
})
```

Constructors accept a configuration table. They also accept a string as shorthand for `Text`, with an optional callback:

```lua
Widget:Button("Refresh", function()
    print("Refresh")
end)

Widget:Paragraph("Ready")
```

Use method calls with a colon. Retain the returned component object if its value, text or visibility needs to change later. Most callbacks are not invoked during component creation. Programmatic setters generally update silently unless their signature explicitly requests a callback; consult the component reference.

## Library API

| Member | Description |
| --- | --- |
| `CreateWindow(config)` | Create a window. |
| `CreateWidget(config)` | Create a widget. |
| `Notify(config)` | Display a notification. |
| `Notify(title, description)` | String shorthand for notifications. |
| `Unload()` | Destroy windows, widgets and the standalone notification GUI owned by this library instance. |
| `Destroy()` | Alias for `Unload()`. |
| `Version` | Version string. |
| `Theme` | Default theme table. |
| `NotificationsEnabled` | Global notification setting for this library instance; defaults to true. |

Do not call methods on a destroyed component or interface. Releasing library-owned UI is distinct from stopping code you started yourself. See [widget cleanup](widgets.md#cleanup) for managing external connections.

## Reference

- [Windows](windows.md)
- [Widgets](widgets.md)
- [Components](components.md)
- [Configuration](configuration.md)
- [Appearance and notifications](appearance.md)

The reference describes the current implementation. Runtime behavior depends on available GUI and filesystem services; it is not a compatibility guarantee for every environment.
