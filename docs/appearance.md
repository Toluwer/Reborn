# Appearance

[Guides](README.md) | [Example](../examples/backgrounds.luau)

## Themes

```luau
window:SetTheme("Purple")
window.ThemeManager:SetColor("Surface", "#191921")

local settings = window:Tab("Settings", "settings")
window:ThemeSection(settings)
```

Presets are Blue, Red, Orange, Yellow, Green, Teal, Purple, Pink, Gray and White.

![Reborn mobile](assets/mobileLayout.png)

| Theme method | Effect |
| --- | --- |
| `Save(name)`, `Load(name)` | Save or apply a palette |
| `List()`, `Delete(name)` | Manage palettes |
| `SetDefault(name)`, `LoadDefault()` | Set or load the startup palette |
| `Export()`, `Import(json)` | Share a palette |
| `Reset()` | Restore default colors |
| `SetColor(slot, color)` | Update one color |
| `Contrast(foreground, background)` | Read the contrast ratio |

## Backgrounds

```luau
window:Appearance("Editor")

local background = window:SetBackground({
    Source = "Yosemite",
    Fit = "Crop",
    Blur = 2,
    Dim = 0.25,
    Opacity = 1,
})

background:SetBlur(4)
```

Use a bundled image, a workspace file path or image bytes. Supported formats include PNG, JPEG, GIF, WebP, BMP, TGA, QOI and ICO.

For MP4 and WebM, prepare the files with `node tools/import-videos.mjs "<folder>" --watch`. Keep the generated files beside the video.

| Background method | Effect |
| --- | --- |
| `Configure(options)`, `Set(source)` | Set the source and rendering |
| `SetBlur(value)`, `SetDim(value)`, `SetOpacity(value)` | Change effects |
| `Get()`, `GetError()`, `GetFolder()` | Read source, errors or folder |
| `List(extra?)`, `Refresh()` | List or refresh sources |
| `Snapshot()` | Get image sampling data |

A section's `Background` control also supports `Sync(list?)` and `Destroy()`.

## Images and previews

```luau
local preview = window:Tab("Media", "image"):Section("Preview")
preview:Image({ Image = "Grand Teton", Title = "Grand Teton", Height = 160 })

local part = Instance.new("Part")
local scene = preview:Viewport({ Object = part, Height = 180, Interactive = true })
part:Destroy()
scene:SetRotation(30, -12)
```

For video controls, use `Video({ Video = assetId, Looped = true })` with a supported video asset.

## Theme bindings

```luau
local release = window.Theme:Bind(frame, "BackgroundColor3", "Accent")
release()
```

`Theme:Slot(name)` returns a bound slot value. `Theme:Watch(instance, fn)` listens for updates.

Theme slots: Background, Surface, SectionSurface, Overlay, Chip, RowHover, OptionHover, Line, LineStrong, Text, TextMuted, TextFaint, Accent, AccentHover, Success, Error, ToggleOff and Handle.

Derived colors: Root, AccentText, OnAccent, ToggleKnob and Selection.

## Photo credits

[Tunnel View, Yosemite](https://commons.wikimedia.org/wiki/File:Tunnel_view,_Yosemite.jpg) by Ted Wakabayashi and [Grand Teton Mountains](https://commons.wikimedia.org/wiki/File:GrandTetonMountains.jpg) by ZYjacklin.
