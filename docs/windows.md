# Windows

[Documentation](README.md) · [Widgets](widgets.md) · [Components](components.md)

## CreateWindow

Every new window opens with a device selection screen titled **Choose your device**. It shows icon options for **Desktop** and **Mobile** inside a rounded panel. Selecting Desktop first fades the choice labels and buttons while the rounded panel stays visible; the panel then expands into the desktop window with slow–fast–slow easing, and the window contents fade in after the expansion finishes. The chooser has no solid full-screen backdrop, so the game remains visible behind it. In Stage 1, Mobile has no action. The screen adjusts to the available display size automatically, requires no configuration, and is never shown for `CreateWidget` interfaces. The selection appears again when a new window is created.

```lua
local Window = Reborn:CreateWindow({
    Title = "Preferences",
    Size = Vector2.new(620, 420),
    AutoScale = true,
    Theme = {
        Accent = Color3.fromRGB(44, 103, 197),
    },
})
```

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | "Reborn" | Header text and initial configuration namespace. |
| `Size` | Vector2 | (700, 530) | Logical window design dimensions, with a layout-derived minimum; limited by the available display. |
| `AutoScale` | boolean | false | Scale the entire window and its controls proportionally to the user's display size. |
| `Theme` | table | Default theme | Overrides individual theme colors. |
| `Parent` | Instance | Resolved by library | Optional GUI parent. |
| `ToggleKey` | string | nil | Text used in the minimized pill's opening hint. Does not register a keybind. |

A window supports dragging by the header and resizing at the lower-right corner. When `AutoScale = true`, its `Size` is a logical design size: the entire interface (including text, controls, spacing, icons and the minimized pill) scales to the display. The scale uses a 1280 × 720 reference viewport: a 1920 × 1080 screen gives 1.5× scale, 2560 × 1440 gives 2×, and 3840 × 2160 gives 3×. Smaller or portrait displays scale within 96% of the viewport width and 88% of the height. There is no artificial 1.5× cap. Display changes update the scale without measuring the contents of tabs.

The minimized pill remains at its original physical size (34 pixels high, with width based on its title) on every display; it is not scaled by `AutoScale`. Its hover expansion and multi-pill spacing also use unscaled screen pixels. The main window continues to scale proportionally.

Manual resizing scales the header, sidebar, controls, text, icons, and spacing proportionally inside the window. The smaller width/height ratio against the original `Size` is used to preserve proportions instead of stretching. When the resized aspect ratio differs significantly, some empty space may remain. This is independent of display-based `AutoScale`, and the minimized pill stays fixed in screen pixels.

The window cannot shrink below the geometry needed by the sidebar and controls (approximately 565 × 326 logical pixels with the default theme). Tabs configured with `SetColumns(2)` always keep their two columns side by side, including when the window is manually resized. The window's existing minimum width limits how narrow it can become; individual control labels may truncate when space is limited. The initial size and the resize grip use the same minimum, adjusted for unusually small viewports. Large or long tab contents scroll. User resizing changes the logical dimensions and scales the controls while preserving the active display scale; the window retains the new dimensions when the display changes. The existing sidebar shades, divider and rounded corners remain unchanged. The `AutoScale` option can be switched using `Window:SetAutoScale(boolean)`. Leaving it disabled uses fixed-size behavior at scale 1.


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
- `Tab:Section(name, badge?)` returns a section. The optional badge is a short text label. Click the section heading or chevron to collapse or expand the controls.
- `Tab:SetColumns(2)` enables a two-column layout. Sections alternate between columns in creation order, including sections created before this call. Other column counts are ignored; there is no public method to revert to a single column.

Sections accept all constructors in the [component reference](components.md). Each tab has its own scrolling area. A section is expanded by default. Clicking its heading toggles a smooth height animation, and other sections automatically move to use the newly available space. The section's controls remain intact while hidden.

```lua
local Movement = Main:Section("Movement")
Movement:Toggle({ Text = "Speed", Value = false })
Movement:Input({ Text = "Jump Power", Value = "60" })

Movement:Collapse()
Movement:Expand()
Movement:SetCollapsed(true)
Movement:SetCollapsed(false, true)
local collapsed = Movement:IsCollapsed()
```

`Collapse()` and `Expand()` animate the section. `ToggleCollapsed()` switches between the two states. `SetCollapsed(value, immediate?)` controls the state directly; pass `true` for the second argument to skip the animation. Only the section's controls collapse; the section title and chevron remain visible.

## Window methods

| Method | Description |
| --- | --- |
| `Tab(name, icon?)` | Add a tab. |
| `SetAutoScale(boolean)` | Enable or disable proportional display-based scaling. |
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
