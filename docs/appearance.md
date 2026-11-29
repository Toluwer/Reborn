# Appearance and notifications

[Documentation](README.md) · [Windows](windows.md) · [Widgets](widgets.md)

## Theme

Pass a partial `Theme` table to either interface. Unspecified keys retain the defaults.

```lua
local Widget = Reborn:CreateWidget({
    Title = "Status",
    Theme = {
        Accent = Color3.fromRGB(68, 125, 210),
        AccentHover = Color3.fromRGB(88, 145, 230),
    },
})
```

Theme values are Color3 values. The default table is exposed as `Reborn.Theme`; each interface receives its own copy at creation. There is no public runtime theme-refresh method. Changing a color in a returned Theme table does not automatically repaint existing components.

| Key | Default | Role |
| --- | --- | --- |
| Background | #111111 | Base background |
| Surface | #181818 | Window and panel surfaces |
| Overlay | #242424 | Component and popup surfaces |
| Chip | #181818 | Keybind chip |
| RowHover | #2D2D2D | Hovered row |
| OptionHover | #2D2D2D | Hovered option |
| Line | #303030 | Subtle line color |
| LineStrong | #383838 | Track and scrollbar color |
| Text | #F4F4F4 | Primary text |
| TextMuted | #AAAAAA | Secondary text |
| TextFaint | #777777 | Muted labels and hints |
| Accent | #2C67C5 | Active controls |
| AccentHover | #3B78D7 | Hovered primary controls |
| Success | #29D391 | Success color |
| Error | #E63C3C | Error color |
| ToggleOff | #2D2D2D | Inactive switch |
| Handle | #F4F4F4 | Slider and switch handle |

See [Theme.luau](../lib/Theme.luau) for the source defaults.

## Icons

Tab icons and list item icons use the bundled Lucide icon map. Pass a name such as "home", "settings", "folder", "star", or "clock".

```lua
local Main = Window:Tab("Main", "home")
local Settings = Window:Tab("Settings", "settings")
```

The supported names are defined in [Icons.luau](../lib/Icons.luau). An unrecognized name produces no icon. Reborn does not expose an icon-registration API.

## Notifications

Notifications can be created through the library, a window, or a widget.

```lua
Widget:Notify({
    Title = "Saved",
    Description = "Preferences updated.",
    Type = "success",
    Duration = 3,
})

Reborn:Notify("Ready", "Initialization complete.")
```

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | "Notification" | Heading. |
| `Description` | string | "" | Optional message. |
| `Type` | string | "info" | "info", "success", or "error"; unknown types use info. |
| `Duration` | number | 3.6 | Seconds until dismissal. |

A duration greater than 0 and less than 3600 schedules automatic dismissal. Other numeric durations leave the notification until it is clicked, displaced by newer notifications, or its owner is destroyed. Each notification layer keeps at most five active entries.

`Reborn:Notify` uses the latest window in that library instance if one exists, otherwise a standalone notification layer. To associate a notification with a specific widget, call `Widget:Notify`.

```lua
Reborn.NotificationsEnabled = false
```

This setting prevents new notifications from being created in the library instance. Existing notifications are not automatically dismissed.

## Rendering

The current standalone build uses regular GUI frames with property-based opacity transitions. Window and widget fades, popovers and component animations are handled internally. There is no public animation-duration option for the interface itself; ProgressBar has its own Duration option.
