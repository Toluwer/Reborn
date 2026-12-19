# Windows

[Documentation](README.md) · [Widgets](widgets.md) · [Components](components.md)

## CreateWindow

```lua
local Window = Reborn:CreateWindow({
    Title = "Preferences",
    Size = Vector2.new(700, 530),
    AutoScale = true,
    Theme = {
        Accent = Color3.fromRGB(44, 103, 197),
    },
})
```

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | "Reborn" | Header text and initial configuration namespace. |
| `Size` | Vector2 | (700, 530) | Requested width and height in pixels, limited by viewport size. |
| `AutoScale` | boolean | false | Fit the window dimensions to the controls in all tabs, without scaling the controls themselves. |
| `Theme` | table | Default theme | Overrides individual theme colors. |
| `Parent` | Instance | Resolved by library | Optional GUI parent. |
| `ToggleKey` | string | nil | Text used in the minimized pill's opening hint. Does not register a keybind. |

A window supports dragging by the header and resizing at the lower-right corner. Its initial size is limited to 96% of viewport width and 88% of viewport height. With `AutoScale = true`, the window measures visible controls in every section of every tab. Two-column tabs are measured by their taller column; the greatest required tab height is used, so switching tabs does not resize the window. AutoScale uses a comfortable starting width based on Reborn's normal window geometry, and increases it only when controls require more room. It does not try to make every label fit without truncation or expand to the full viewport. Height is calculated from the tallest tab but capped at a balanced window size, leaving longer tabs scrollable. The normal geometric limits apply even when `Size` is omitted; a provided `Size` can reduce those limits. The available viewport also limits both dimensions. Scrolling handles content that cannot fit within this limit. Changes to the amount or visibility of content trigger recalculation.

AutoScale changes the **window dimensions only**, never the size of the text, icons, buttons, or other controls. The sidebar and divider extend to the bottom edge of the rounded window. The bottom-left corner keeps the sidebar shade, while the bottom-right remains the main surface shade; there is no separate footer strip. Manual resizing uses minimum dimensions derived from the sidebar, padding, and control geometry rather than separate hard-coded pixel thresholds. It also starts from the current rendered dimensions so interrupting an automatic resize does not snap the window back. Dragging the resize grip disables AutoScale until `SetAutoScale(true)` is called. Without AutoScale, the existing fixed-size behavior remains the default.

## Tabs and sections

```lua
local Main = Window:Tab("Main", "home")
Main:SetColumns(2)

local General = Main:Section("General")
local Display = Main:Section("Display", "NEW")

General:Toggle({ Text = "Enabled", Value = true })
Display:Slider({ Text = "Scale", Min = 1, Max = 10, Value = 5 })
```

- `Window:Tab(name, icon?)` returns a tab. The first tab becomes active automatically. Use a supported icon name or omit the icon.
- `Tab:Section(name, badge?)` returns a section. The optional badge is a short text label.
- `Tab:SetColumns(2)` enables a two-column layout. Sections alternate between columns in creation order, including sections created before this call. Other column counts are ignored; there is no public method to revert to a single column.

Sections accept all constructors in the [component reference](components.md). Each tab has its own scrolling area.

## Window methods

| Method | Description |
| --- | --- |
| `Tab(name, icon?)` | Add a tab. |
| `SetAutoScale(boolean)` | Enable or disable content-based automatic window sizing. |
| `Search(query)` | Filter components using the query. Pass an empty string to clear the filter. |
| `SetTitle(text)` | Update header text. The initial profile namespace and minimized pill title are unchanged. |
| `Minimize()` | Shrink the window into its pill. |
| `Toggle()` | Minimize an open window, restore a minimized window, or reopen a hidden window. |
| `SetVisible(true)` | Restore or reopen the window. |
| `SetVisible(false)` | Hide the window without destroying it. |
| `Notify(config)` | Show a window-owned notification. Also accepts title and description strings. |
| `Destroy()` | Immediately destroy this window and release library-owned resources. |

`Title`, `Theme` and `Gui` are exposed on the returned object. Use the methods above rather than modifying internal state.

The configuration methods are documented in [Configuration](configuration.md).

## Search

```lua
Window:Search("scale")
Window:Search("")
```

Search is available through `Window:Search(query)` rather than a header button. It is case-insensitive and operates on registered component text. Dropdown option labels are included. It is not a search of arbitrary component values. A manually hidden component stays hidden when the search is cleared.

## Minimized pills

Minimizing preserves component values and the window's previous position. Clicking its pill restores it. Multiple minimized windows using the current library and sharing a GUI parent arrange their pills in centered rows. They reposition when a pill appears, expands, or disappears.

## Binding a shortcut

Use a keybind component to register an actual shortcut. Assigning `ToggleKey` only changes the pill hint.

```lua
Window.ToggleKey = "Right Shift"

General:Keybind({
    Text = "Toggle window",
    Value = "Right Shift",
    Callback = function()
        Window:Toggle()
    end,
})
```

## Hiding and closing

`SetVisible(false)` preserves the window for later use. The header's close button opens a confirmation dialog; accepting it destroys the window after its closing animation. `Destroy()` bypasses confirmation and destroys it directly.

[Full window example](../examples/basic.luau)
