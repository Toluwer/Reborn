# Appearance

[All guides](README.md) | [Background example](../examples/backgrounds.luau)

## Add the Background tab

```luau
local window = Reborn:CreateWindow({ Title = "Reborn", Theme = "Teal" })
local background, page = window:Appearance("Editor")
```

The tab includes a source picker, blur, dimming, opacity and theme controls. Choose a stable name such as `"Editor"` to keep the same appearance between sessions. With file access, these settings live in `reborn-backgrounds/Editor.json`.

![Mobile layout with the Background tab open and Teal selected](assets/mobile.png)

When Reborn can sample the background, choose **Auto** to match the accent to the image or **Pick color** to select a point yourself.

## Themes

Pass a preset, a hex color or a Color3 to `window:SetTheme`. The preset names are Blue, Red, Orange, Yellow, Green, Teal, Purple, Pink, Gray and White.

```luau
window:SetTheme("Purple")
window.ThemeManager:SetColor("Surface", "#191921")

local settings = window:Tab("Settings", "settings")
window:ThemeSection(settings)
```

Use `window.Theme.Accent` for the current accent. To keep a custom object in sync, bind its property with `window.Theme:Bind(frame, "BackgroundColor3", "Accent")`. Call the returned function to stop updates.

| ThemeManager method | Purpose |
| --- | --- |
| `Save("Night")` and `Load("Night")` | Store or apply a palette |
| `List()` and `Delete("Night")` | Manage saved palettes |
| `SetDefault("Night")` | Load a saved palette at startup |
| `SetDefault(nil)` | Clear the startup choice |
| `Export()` and `Import(json)` | Share a palette as JSON |
| `Reset()` | Restore the default colors |

A [profile](configuration.md) can also restore a palette. Set `Config.IncludeTheme` to false to keep the current colors when loading a profile.

## Choose a background

Choose Yosemite or Grand Teton, enter a file path, or put images and GIFs in `reborn-backgrounds` and click **Refresh backgrounds**. Saved profiles use this same folder. For MP4 or WebM backgrounds, run `node tools/import-videos.mjs "<workspace>/reborn-backgrounds" --watch` to prepare the video.

```luau
local layer = window:SetBackground({
    Source = "Yosemite",
    Fit = "Crop",
    Blur = 2,
    Dim = 0.25,
    Opacity = 1,
})
```

| Option | Values |
| --- | --- |
| `Fit` | `Crop` fills the window, `Contain` keeps the whole image, `Stretch` matches both edges |
| `Blur` | 0 to 10 |
| `Dim` | 0 to 0.85 |
| `Opacity` | 0 to 1 |

Change the layer with `SetBlur`, `SetDim` or `SetOpacity`. Use `layer:Set(nil)` to clear it. Check `layer:GetError()` if it stays blank.

Pass a photo name, a local file path such as `Images/sunset.png`, or encoded image bytes. Paths use the runtime workspace and require `readfile`. Web links are rejected. Local video playback depends on the runtime. For a video background, set `MediaType = "Video"` and pass a permitted video source.

## Media controls

```luau
local media = window:Tab("Media", "image")
local preview = media:Section("Preview")
local image = preview:Image({
    Image = "Grand Teton", Title = "Grand Teton", ScaleType = "Crop",
    Height = 160,
})

local part = Instance.new("Part")
local scene = preview:Viewport({
    Object = part,
    Height = 180,
    Interactive = true,
})
part:Destroy()
scene:SetRotation(30, -12)
```

Use `image:SetImage(source)` to swap images. Use `scene:Focus()` and `scene:SetZoom(1)` to reset the view.

For a playable video control, pass a permitted Roblox video asset to `preview:Video({ Video = assetId, Looped = true, Volume = 0 })`. The control supports `Play`, `Pause`, `Seek` and `SetVolume`.

## Photos

[Tunnel View, Yosemite](https://commons.wikimedia.org/wiki/File:Tunnel_view,_Yosemite.jpg) by Ted Wakabayashi and [Grand Teton Mountains](https://commons.wikimedia.org/wiki/File:GrandTetonMountains.jpg) by ZYjacklin are public domain.
