<p align="center">
  <img src="docs/assets/reborn.png" width="112" alt="Reborn">
</p>

<h1 align="center">Reborn</h1>

<p align="center">A Luau UI library for desktop and mobile.</p>

<p align="center">
  <a href="docs/README.md">Documentation</a> |
  <a href="examples/README.md">Examples</a> |
  <a href="src/Reborn.luau">Source</a>
</p>

![Reborn desktop](docs/assets/window.png)

## Get started

```luau
local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()

local window = reborn:CreateWindow({
    Title = "Reborn",
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
})
local tab = window:Tab("Main", "home")
tab:SetColumns(2)

local controls = tab:Section("Controls")
local preview = tab:Section("Preview")
local meter = preview:ProgressBar({ Text = "Volume", Value = 65 })

controls:Slider({
    Text = "Volume",
    Value = 65,
    Suffix = "%",
    Callback = function(value)
        meter:Set(value)
    end,
})
```

## Examples

[Window](examples/basic.luau) | [Mobile](examples/mobile.luau) | [Widget](examples/widgets.luau) | [Backgrounds](examples/backgrounds.luau) | [Key window](examples/access.luau)

[API reference](docs/api.md) | [Control options](docs/options.md)
