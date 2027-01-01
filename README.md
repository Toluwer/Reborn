<p align="center">
  <img src="docs/assets/reborn.png" width="112" alt="Reborn icon">
</p>

<h1 align="center">Reborn</h1>

<p align="center">A Luau UI library for desktop and mobile executors.</p>

<p align="center">
  <a href="docs/README.md">Documentation</a> |
  <a href="examples/README.md">Examples</a> |
  <a href="src/Reborn.luau">Library source</a>
</p>

## Load Reborn

```luau
local reborn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"))()
```

![Reborn on desktop with a sidebar, two columns of controls and a live brightness preview](docs/assets/desktop.png)

One script supports both layouts. Desktop puts tabs in a sidebar. Mobile moves them to the top and adds touch buttons for the shortcuts you choose.

## Quick start

Run this below the loader to build a volume slider with a live meter and a reset button.

```luau
local window = reborn:CreateWindow({
    Title = "Audio",
    ToggleKeybind = "RightShift",
})

local tab = window:Tab("Mixer", "sliders-horizontal")
local section = tab:Section("Output")
local level = section:ProgressBar({ Text = "Volume", Value = 65 })

local volume = section:Slider({
    Text = "Master",
    Min = 0,
    Max = 100,
    Value = 65,
    Suffix = "%",
    Callback = function(value)
        level:Set(value)
    end,
})

section:Button("Reset", function()
    volume:Set(65, true)
end)
```

Choose Desktop or Mobile. Drag **Master** to update the meter. **Reset** returns both controls to 65%. Press **Right Shift** to hide or restore the window.

See [installation](docs/README.md#installation) for executor requirements and version pinning.

## Examples

| Build | Source |
| --- | --- |
| A two-column window with search, dialogs and saved settings | [Controls](examples/basic.luau) |
| Tap, hold and toggle actions on mobile | [Mobile controls](examples/mobile-actions.luau) |
| A floating panel with its own shortcuts | [Widget](examples/widgets.luau) |
| A background picker for bundled photos | [Backgrounds](examples/backgrounds.luau) |
| A separate access window before your app starts | [Key windows](docs/key-system.md) |

[Browse the API](docs/api.md), [check control options](docs/control-options.md) or [build Reborn from source](docs/development.md).
