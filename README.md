# Reborn

A Luau UI library for tabbed windows and independent floating widgets. Both interfaces use the same components, theme, and configuration API.

## Quick start

```lua
local Reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local Window = Reborn:CreateWindow({
    Title = "Example",
    Size = Vector2.new(620, 420),
    AutoScale = true,
})

local General = Window:Tab("Main", "home"):Section("General")

General:Toggle({
    Text = "Enabled",
    Value = false,
    Callback = function(value)
        print(value)
    end,
})
```

## Widgets

Create compact panels without tabs or a sidebar. Widgets can run alongside a window or independently.

```lua
local Widget = Reborn:CreateWidget({
    Title = "Status",
    Width = 260,
})

local Progress = Widget:ProgressBar({
    Text = "Progress",
    Max = 100,
    Value = 25,
})

Progress:Set(75)
```

## Documentation

| Guide | Contents |
| --- | --- |
| [Getting started](docs/README.md) | Loading, API conventions, and choosing an interface |
| [Windows](docs/windows.md) | Tabs, sections, search, visibility, and minimized pills |
| [Widgets](docs/widgets.md) | Multiple panels, sizing, collapsing, and cleanup |
| [Components](docs/components.md) | Options, methods, and callbacks for all 12 components |
| [Configuration](docs/configuration.md) | Flags, profiles, persistence, and return values |
| [Appearance and notifications](docs/appearance.md) | Theme colors, icons, and notification options |

## Examples

- [Tabbed window](examples/basic.luau)
- [Backgrounds](examples/backgrounds.luau)
- [Multiple widgets](examples/widgets.luau)

## Development

Regenerate the standalone script with `node tools/build.mjs`. Run the media decoder and source validation checks from the repository root with `lune run tests/media.luau`.

Local MP4/WebM backgrounds use the [video importer](docs/components.md#local-video-import). With Node.js and FFmpeg installed, run `node tools/import-videos.mjs <background-folder> --watch`. Test conversion with `node tests/video-import.mjs` (or pass the FFmpeg executable path).

## Credits

Icons are supplied by [Latte Softworks' lucide-roblox](https://github.com/latte-soft/lucide-roblox) (MIT) and [Lucide](https://lucide.dev) (ISC), not by an embedded sprite table. Reborn loads the installed Wally package or fetches a pinned upstream catalog for the standalone script. See [icon setup](docs/appearance.md#icons).
