# Reborn

Reborn is a UI library for Roblox written in Luau. It provides tabbed windows and standalone widgets through a shared component API, with support for desktop and mobile input.

[Documentation](docs/README.md) · [Examples](examples)

## Usage

Create a window, add a tab and group controls into sections.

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

For interfaces that do not need tabs or a sidebar, use a widget instead.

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

- [Windows](docs/windows.md) — tabs, sections, sizing and visibility.
- [Widgets](docs/widgets.md) — standalone panels and their lifecycle.
- [Components](docs/components.md) — controls, media, methods and callbacks.
- [Configuration](docs/configuration.md) — flags and saved profiles.
- [Appearance](docs/appearance.md) — themes, icons and notifications.

The [basic example](examples/basic.luau) demonstrates a two-column layout, configuration profiles and mobile action buttons. Separate examples cover [backgrounds](examples/backgrounds.luau) and [multiple widgets](examples/widgets.luau).

## Development

Build the standalone library and run the media validation tests from the repository root:

```sh
node tools/build.mjs
lune run tests/media.luau
```

The optional [video importer](docs/components.md#local-video-import) requires Node.js and FFmpeg. Its tests can be run with `node tests/video-import.mjs`.

## Credits

Icons are provided by [lucide-roblox](https://github.com/latte-soft/lucide-roblox) (MIT) and [Lucide](https://lucide.dev) (ISC).
