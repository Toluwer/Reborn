# Components

[Documentation](README.md) · [Windows](windows.md) · [Widgets](widgets.md)

Every constructor below is available on a section or widget. The examples use `Section`; replace it with a widget object to create the same control in a widget.

## Common options and methods

| Option | Description |
| --- | --- |
| `Text` | Component label or content. |
| `Tooltip` | Text shown on supported hover targets. |
| `Flag` | Unique string key for saving supported component values. |
| `Width` | Where supported, a number greater than 0 and less than 1 specifies a fraction of available width; 1 or more specifies pixels. |

Components return an object with these shared methods:

| Method | Description |
| --- | --- |
| `SetEnabled(bool)` | Enable or disable the component. |
| `SetVisible(bool)` | Show or hide the component. |
| `SetTooltip(text)` | Replace or clear its tooltip. |
| `Destroy()` | Remove the component and release library-owned resources. |

Constructors do not accept a universal initial `Enabled` or `Visible` option. Call the methods on the returned object instead. A row container does not recursively disable its children when its own `SetEnabled` method is called.

## Component index

[Button](#button) · [Toggle](#toggle) · [Slider](#slider) · [ProgressBar](#progressbar) · [Dropdown](#dropdown) · [Input](#input) · [Keybind](#keybind) · [ColorPicker](#colorpicker) · [Paragraph](#paragraph) · [Image](#image) · [Background](#background) · [Row](#row)

## Button

Runs a callback when activated.

```lua
local Apply = Section:Button({
    Text = "Apply",
    Primary = true,
    Callback = function()
        print("Applied")
    end,
})

Apply:Set("Apply changes")
```

| Option | Default | Description |
| --- | --- | --- |
| `Text` | "Button" | Button text. |
| `Primary` | false | Use the accent color. |
| `Width` | Full width | Pixel width, fractional width, or "auto" for text-based initial sizing. |
| `Callback` | nil | `function()` |

`Set(text)` changes the caption without activating the callback. `Button` exposes the underlying TextButton. Auto width is measured at creation, not recalculated by `Set`.

## Toggle

A boolean switch.

```lua
local Enabled = Section:Toggle({
    Text = "Enabled",
    Value = false,
    Flag = "enabled",
    Callback = function(value)
        print(value)
    end,
})

Enabled:Set(true, true)
```

| Option | Default | Description |
| --- | --- | --- |
| `Text` | "" | Label. |
| `Value` | false | Initial boolean. |
| `Width` | Full width | Row width. |
| `Callback` | nil | `function(value: boolean)` |

`Value` holds the current state. `Set(value, fire?)` updates it; pass true for `fire` to invoke the callback.

## Slider

An adjustable numeric value.

```lua
local Volume = Section:Slider({
    Text = "Volume",
    Min = 0,
    Max = 100,
    Step = 5,
    Value = 50,
    Suffix = "%",
    Flag = "volume",
    Callback = function(value)
        print(value)
    end,
})

Volume:Set(75)
Volume:SetRange(0, 200)
```

| Option | Default | Description |
| --- | --- | --- |
| `Text` | "" | Label. |
| `Min` | 0 | Lower bound. |
| `Max` | 100 | Upper bound. |
| `Step` | 1 | Increment relative to the minimum. |
| `Value` | Min | Initial value. |
| `Suffix` | "" | Appended display text. |
| `Format` | nil | `function(value)` returning display text; takes precedence over Suffix. |
| `Width` | Full width | Row width. |
| `Callback` | nil | `function(value: number)` |

`Value` contains the current number. `Set(value, fire?)` clamps and snaps the value. `SetRange(min, max)` returns true for a valid finite range, false otherwise. Range changes clamp the existing value and do not fire the callback.

## ProgressBar

A read-only numeric indicator. Unlike a slider, it has no draggable handle.

```lua
local Progress = Section:ProgressBar({
    Text = "Progress",
    Min = 0,
    Max = 100,
    Value = 25,
    Duration = 0.2,
})

Progress:Set(75)
Progress:Set(100, false)
```

| Option | Default | Description |
| --- | --- | --- |
| `Text` | "" | Label. |
| `Min` | 0 | Lower bound. |
| `Max` | 100 | Upper bound. |
| `Value` | Min | Initial value. |
| `Color` | Theme.Accent | Fill Color3. |
| `ShowValue` | true | Show numeric label. |
| `Suffix` | nil | Display the raw value plus this suffix instead of a percentage. |
| `Format` | nil | `function(value, fraction)` returning display text. |
| `Duration` | 0.20 | Tween duration in seconds, clamped to 0–2. |
| `Width` | Full width | Row width. |

| Method | Description |
| --- | --- |
| `Set(value, animate?)` | Update progress. Animation is enabled by default; false updates instantly. |
| `SetRange(min, max)` | Change bounds and clamp the value immediately. Returns a boolean. |
| `SetText(text)` | Change the label. |
| `SetColor(Color3)` | Change the fill color. |

`Value`, `Min` and `Max` expose the current range and value. Without a suffix or formatter, the label shows the rounded percentage of the range. The formatter receives a fraction from 0 to 1. There is no value-change callback.

For example, a time display can use:

```lua
local Time = Section:ProgressBar({
    Text = "Elapsed",
    Max = 60,
    Value = 15,
    Format = function(value)
        return string.format("%d:%02d", math.floor(value / 60), math.floor(value % 60))
    end,
})
```

## Dropdown

Select one or more options.

```lua
local Mode = Section:Dropdown({
    Text = "Mode",
    Options = { "Automatic", "Manual" },
    Value = "Automatic",
    Callback = function(value)
        print(value)
    end,
})

Mode:Set("Manual", true)
Mode:SetOptions({ "Automatic", "Manual", "Custom" })
```

```lua
local Filters = Section:Dropdown({
    Text = "Filters",
    Options = { "Recent", "Favorites", "Archived" },
    Multi = true,
    Value = { "Recent" },
    Callback = function(values)
        print(table.concat(values, ", "))
    end,
})

Filters:Set({ "Recent", "Favorites" })
```

| Option | Default | Description |
| --- | --- | --- |
| `Text` | "" | Label. |
| `Options` | {} | Array of options. |
| `Multi` | false | Allow multiple selections. |
| `Value` | First option, or {} in multi mode | Initial selection. |
| `Width` | Full width | Row width. |
| `Callback` | nil | Receives the selected value or a copy of the selected array. |

`Value` holds the selection. `Set(value, fire?)` changes it. Multi mode expects an array. `SetOptions(options)` replaces the choices, retaining available selections. In single mode it falls back to the first new option, or an empty string, when the previous choice disappears.

Options are identified by their string representations. Use distinct labels; for example, the number 1 and string "1" are not distinct choices in the current implementation.

## Input

A single-line text field whose width adapts to the contents within the available row width.

```lua
local Name = Section:Input({
    Text = "Name",
    Placeholder = "Enter a name",
    Value = "",
    Live = true,
    Debounce = 0.25,
    Callback = function(text, enterPressed)
        print(text, enterPressed)
    end,
})

Name:Set("Default")
```

| Option | Default | Description |
| --- | --- | --- |
| `Text` | "" | Row label. |
| `Value` | "" | Initial text, converted to a string. |
| `Placeholder` | "" | Placeholder shown when empty. |
| `Live` | false | Enable callbacks as the text changes. |
| `Debounce` | nil | Positive delay in seconds for live callbacks. |
| `Width` | Full width | Row width, not fixed text-field width. |
| `Callback` | nil | `function(text: string, enterPressed: boolean)` |

`Text` holds the current string. `Set(text)` updates it without firing the callback. Losing focus invokes the callback whether or not Live is enabled. Live callbacks receive false for the second argument. A pending debounced live callback is invalidated when focus is lost.

## Keybind

Registers a keyboard or mouse shortcut. The user can click the key chip to change its binding.

```lua
local Shortcut = Section:Keybind({
    Text = "Show details",
    Value = "K",
    Mode = "Toggle",
    Callback = function(active, name)
        print(active, name)
    end,
})

Shortcut:Set("Right Shift")
```

| Option | Default | Description |
| --- | --- | --- |
| `Text` | "" | Label. |
| `Value` | "None" | Key name, such as "K", "Right Shift", or "Left Mouse". |
| `Mode` | "Always" | "Always", "Toggle", or "Hold". |
| `Width` | Full width | Row width. |
| `Callback` | nil | Signature depends on Mode. |

| Mode | Callback |
| --- | --- |
| Always | `function(name, input, gameProcessed)` on a matching press. |
| Toggle | `function(active, name, input, gameProcessed)` with alternating active state. |
| Hold | `function(active, name, input, gameProcessed)` on press and release. |

The exposed state includes `Name`, `KeyCode`, `UserInputType`, `Mode` and `Active`. `Set(name)` changes the binding silently and resets Active. Use "None" to clear it. Escape cancels listening; Backspace clears a binding while listening. Mouse binding names are "Left Mouse", "Right Mouse", and "Middle Mouse".

Keybind presses are dispatched when the input is not game-processed. Hiding or collapsing an interface is not equivalent to disabling its keybinds.

## ColorPicker

Select a color using the saturation/value and hue controls.

```lua
local Accent = Section:ColorPicker({
    Text = "Accent",
    Value = "#2C67C5",
    Flag = "accent",
    Callback = function(hex, color)
        print(hex, color)
    end,
})

Accent:Set(Color3.fromRGB(30, 120, 200), true)
```

| Option | Default | Description |
| --- | --- | --- |
| `Text` | "" | Label. |
| `Value` | Theme.Accent | Color3 or six-digit hexadecimal string, with optional #. |
| `Width` | Full width | Row width. |
| `Callback` | nil | `function(hex: string, color: Color3)` |

`Hex` exposes the current hexadecimal color. `Set(color, fire?)` accepts the same formats as Value. Invalid inputs are ignored.

## Paragraph

Wrapped text with automatic height.

```lua
local Status = Section:Paragraph("Ready")
Status:Set("Changes saved.")
```

The configuration table accepts `Text` and `Tooltip`. `Set(text)` changes the text; `Label` exposes the underlying TextLabel. Paragraphs are not included in saved profiles.

## Image

An image card that loads a remote URL or a local image file and reports errors instead of showing an empty frame.

```lua
local Picture = Section:Image({
    Image = "https://raw.githubusercontent.com/Toluwer/Reborn/main/examples/assets/preview.png",
    Height = 180,
    Title = "Preview",
    Subtitle = "Remote PNG",
    ScaleType = "Fit",
})

Picture:SetImage("https://example.com/another-photo.jpg")
```

| Option | Default | Description |
| --- | --- | --- |
| `Image` | `Text` if omitted | HTTP(S) image URL or local file path. |
| `Height` | 156 | Component height, clamped to accommodate its caption. |
| `ScaleType` | "Fit" | "Fit", "Crop", or "Stretch". |
| `Title` | nil | Optional caption title. |
| `Subtitle` | nil | Optional second caption line. |
| `Meta` | nil | Optional right-aligned metadata. |
| `Width` | Full width | Component width. |
| `Callback` | nil | `function()` on activation. |
| `OnLoaded` | nil | `function(source)` on successful image load. |
| `OnError` | nil | `function(message)` when loading fails. |

Remote images are downloaded, checked for PNG, JPEG, WebP, GIF, or BMP signatures, cached locally, and displayed through a file-backed content URI. This path requires runtime support for HTTP requests, local file writing, and local image loading (for example, `writefile` and `getcustomasset`). Unsupported formats and blocked requests show an error within the card. The component does not require uploading an image to Roblox; standard Roblox clients do not provide the local-file capability needed for this route.

The download limit is 6 MB per image. Recognizing the format does not guarantee that every runtime can decode it, and GIF animation may not be supported.

`SetImage(source)` and `Set(source)` load a new image. `SetTitle`, `SetSubtitle` and `SetMeta` update existing caption labels. The returned `Image` is the underlying ImageLabel; `Source`, `Loaded`, and `Error` expose current status.

## Background

Controls a decorative backdrop for the entire Reborn window or widget. `Background` can be configured at creation, changed programmatically, or exposed to other users as an appearance selector. The backdrop never captures pointer input, and GIF frames are not re-decoded while the UI resizes.

```lua
local Window = Reborn:CreateWindow({
    Title = "Example",
    Background = {
        Source = "rbxassetid://123456789",
        Fit = "Crop",
        Blur = 2,
        Dim = 0.2,
    },
})

local Appearance = Window:Tab("Appearance"):Section("Background")
local Background = Appearance:Background({
    AllowUserChange = true,
    Images = {
        { Name = "Original", Source = "rbxassetid://123456789" },
        { Name = "Alternate", Source = "https://example.com/background.gif" },
    },
    Blur = 2,
    Dim = 0.2,
})

Background:SetBlur(3)
Background:Refresh()
```

Replace the example asset ID and URL with your own assets. You can also call `Window:SetBackground(config)`, `Window:Background(config)`, `Widget:SetBackground(config)`, or `Widget:Background(config)`.

| Option | Default | Description |
| --- | --- | --- |
| `Source` / `Image` | nil | Roblox asset ID or URI, direct HTTP(S) image URL, or local file path. |
| `Images` | {} | Built-in choices. Strings or objects with `Name` and `Source` / `Image` / `Asset`. |
| `AllowUserChange` | false | When used on a section or widget, adds image selection, custom source input, blur slider, and refresh control. |
| `Fit` | "Crop" | "Crop", "Contain", or "Stretch". |
| `Blur` | 0 | Blur strength from 0 to 10. Custom GIF, PNG, JPEG, and BMP backgrounds use pixel-sampled box blur; Roblox asset backgrounds retain the soft multi-layer approximation. |
| `Opacity` | 1 | Background opacity from 0 to 1. |
| `Dim` | 0 | Dark overlay strength from 0 to 0.85, to improve control readability. |
| `Resolution` | 48 | Maximum sample dimension for custom images and GIFs, clamped to 12–72. Higher settings consume more GUI elements. |
| `OnError` | nil | `function(message)` called on load or decode errors. |
| `Callback` | nil | `function(source)` called when a user selects or enters a background. |

A user-enabled background component can add multiple control rows to the containing section or widget. When `AllowUserChange` is false, calling `Section:Background` sets the backdrop without adding controls. `Window:SetBackground` and the creation-time `Background` option likewise configure the backdrop without adding a selector.

`Set(sourceOrName)` changes the image. `SetBlur(number)`, `SetOpacity(number)`, and `SetDim(number)` adjust appearance. `Refresh()` rescans available images. `GetError()` returns the most recent loading error, and `Folder` is the folder name.

Reborn attempts to create `reborn-backgrounds` when the runtime offers `makefolder` and `isfolder`. Users can add GIF, PNG, JPG, JPEG, or BMP files there and click **Refresh backgrounds**, provided `listfiles` and `readfile` are available. Downloaded images are saved there when file writing is available, but remote GIF, PNG, JPEG, and BMP backgrounds can be decoded directly from their downloaded bytes without writing files or using `getcustomasset`. Normal Roblox clients cannot create or browse arbitrary local folders; a file-capable runtime is required to import local files. Roblox asset IDs remain usable without local-file access.

GIF87a and GIF89a retain the existing pure Luau animation decoder with color tables, LZW decompression, interlaced frames, transparency, timing, and disposal. PNG (including indexed and interlaced PNG), baseline JPEG, and uncompressed 24-bit or 32-bit BMP use a separate pure Luau image decoder built on Luau `buffer`. Both decoders render through non-interactive GUI frames, not `ImageLabel` or custom image assets. WebP and progressive JPEG need conversion to PNG or baseline JPEG. This is intentionally resolution-limited for performance, not a full-resolution photographic texture renderer. GIF files are limited to 6 MB, 120 frames, and a bounded amount of decoded pixel data; unsupported or oversized files fail gracefully instead of freezing the UI. HTTP(S) access is runtime-dependent, and the component cannot bypass Roblox's asset or network restrictions.

## Row

A horizontal container for small controls.

```lua
local Actions = Section:Row({ Gap = 8 })

Actions:Button("Reset", function()
    print("Reset")
end)

Actions:Button({
    Text = "Save",
    Primary = true,
    Width = 80,
    Callback = function()
        print("Save")
    end,
})
```

`Gap` defaults to 8 pixels. Children without explicit widths share the remaining space. Children with explicit widths reserve their own space.

Row supports exactly five child constructors: `Button`, `Toggle`, `Dropdown`, `Keybind` and `ColorPicker`. Larger components such as Slider and ProgressBar belong directly to the section or widget.

Destroying a row also destroys its children. Hiding the row hides its child controls.
