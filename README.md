# Reborn

Reborn is a UI library for Roblox.

## Usage

```lua
local Reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local Window = Reborn:CreateWindow({
    Title = "Example",
    Size = Vector2.new(620, 420),
})

local Section = Window:Tab("Main", "home"):Section("General")

Section:Toggle({
    Text = "Enabled",
    Value = false,
    Callback = function(value)
        print(value)
    end,
})
```

## Documentation

- [Getting started](docs/README.md)
- [Windows](docs/windows.md)
- [Widgets](docs/widgets.md)
- [Components](docs/components.md)
- [Configuration](docs/configuration.md)
- [Appearance and notifications](docs/appearance.md)

## Examples

- [Tabbed window](examples/basic.luau)
- [Standalone widgets](examples/widgets.luau)
- [Custom backgrounds](examples/backgrounds.luau)

## Development

Build with Node.js and run the media tests with Lune.

```sh
node tools/build.mjs
lune run tests/media.luau
```

See the [video importer](docs/components.md#local-video-import) for local video backgrounds.

## Credits

Icons: [lucide-roblox](https://github.com/latte-soft/lucide-roblox) (MIT) and [Lucide](https://lucide.dev) (ISC).
