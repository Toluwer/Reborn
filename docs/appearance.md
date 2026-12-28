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

Each window or widget has its own palette. Set `Theme` to a preset name, a Color3, a six-digit hex string starting with #, or a table of Color3 overrides. Use `Window:SetTheme("Teal")` or `Widget:SetTheme("#FC956D")` to change accents on existing controls. Set surface overrides at creation time. Custom progress colors and color picker values stay independent.

`Reborn.ThemeNames` lists Blue, Red, Orange, Yellow, Green, Teal, Purple, Pink, Gray and White. `Reborn.Themes` maps each name to its root color. Blue is the original default. Dark sampled colors are lightened for active controls. Enabled switches have a white knob on all presets except White, which uses black. Auto and picked colors use the higher-contrast black or white knob. Selection highlights stay neutral.

```lua
local tab = Window:Tab("Background", "image")
tab:SetColumns(2)
tab:Section("Source"):Background({ AllowUserChange = true })
local picker = tab:Section("Display"):ThemePicker({
    Value = "Blue",
    Callback = function(value) print(value) end,
})
```

With a readable background, choose Auto to match the visible area when the image changes. Pick color opens a magnifier. Drag it on the image with a mouse or touch, then press Apply or Cancel. GIFs and imported videos use their first frame. Native video and assets without readable pixels do not support sampling.

Save the callback value (preset name, `"Auto"` or `"#RRGGBB"`) and pass it back as `Value`. The control also provides `:Get()`, `:Set(value, fireCallback)`, `:Pick()` and `:Destroy()`. See [the background example](../examples/backgrounds.luau).

| Key | Default | Role |
| --- | --- | --- |
| Background | #111111 | Base background |
| Surface | #181818 | Window and panel surfaces |
| SectionSurface | #1E1E1E | Visible background of collapsible section containers |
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

Window header and sidebar separators use faint inset rules that fade toward their ends. They use the theme's `Line` color at reduced opacity. The sidebar shares the window's `Surface` shade and lets custom backgrounds show through. Desktop tab hover and selection use low-opacity tints derived from `Text`, preserving the background underneath instead of covering it with an opaque block.

## Backgrounds

Windows and widgets can display a configurable background image with cropping, opacity, dimming, and blur options. See [the Background component](components.md#background) for the full API, user-controlled image selection, local `reborn-backgrounds` folder, GIF87a/GIF89a decoder, limits, and supported runtime capabilities. The image is kept behind every interactive control; changing window dimensions never triggers a file download or image re-decode. Static textures, animated GIFs and native looping video can cover the whole window, including the sidebar. Media sources are local files or Roblox assets; media URLs are not supported.

## Icons

Reborn uses [latte-soft/lucide-roblox](https://github.com/latte-soft/lucide-roblox), not a manually embedded list of icons. All icon names supported by the upstream version can be passed directly to a tab or component. Names use Lucide's kebab-case identifiers.

```lua
local Main = Window:Tab("Main", "house")
local Settings = Window:Tab("Settings", "settings")
local Media = Window:Tab("Images", "image")
```

For projects using Wally or Roblox Studio, install the dependency declared in the repository's `wally.toml` (version `latte-soft/lucide-icons@0.1.3`) and make the resulting Lucide ModuleScript available at `ReplicatedStorage.Packages.Lucide`, `ReplicatedStorage.Lucide`, or alongside the Reborn modules. Reborn resolves the installed module and uses its `GetAsset` API.

For standalone `loadstring` use without an installed ModuleScript, Reborn loads the upstream icon catalog once from an exact pinned source commit: [latte-soft/lucide-roblox at 11213a3](https://github.com/latte-soft/lucide-roblox/tree/11213a3a4938c5594e0765d8671f2af52c5ab47e). The catalog is fetched at runtime; icon definitions are not embedded in `src/Reborn.luau`. The runtime must support `game:HttpGet` or `HttpService:GetAsync` and `loadstring`. When neither source is available, the library issues a warning and leaves icon artwork blank rather than crashing UI controls.

An invalid icon name renders no icon. To browse available identifiers, use the [upstream icon index](https://github.com/latte-soft/lucide-roblox/blob/master/md/icon-index.md). Latte Softworks' package is MIT licensed; Lucide icons are ISC licensed.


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
