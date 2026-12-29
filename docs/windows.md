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
| `Size` | Vector2 | (696, 504) | Maximum desktop dimensions in logical pixels. Mobile fits within 608 by 448 pixels and the available safe area. |
| `AutoScale` | boolean | false | Scale the entire window and its controls proportionally to the user's display size. |
| `Theme` | table | Default theme | Overrides individual theme colors. |
| `Parent` | Instance | Resolved by library | Optional GUI parent. |
| `ToggleKey` | string | nil | Text used in the minimized pill's opening hint. Does not register a keybind. |

Drag the header to move the window or use the lower-right corner to resize it. Reborn keeps the text and controls at their current scale as you resize. Large tabs scroll, and two-column layouts keep their columns side by side.

With `AutoScale = true`, the library uses native scale when the design fits and scales down for smaller displays. Use `Window:SetDPIScale(125)` to set 125% manually or `Window:SetDPIScale(nil)` to return to automatic sizing. Minimized pills keep their physical size.

## Key tabs

For a separate window before application startup, see [Key windows and provider links](key-system.md).

```lua
local Access = Window:AddKeyTab("Access", "key")
Access:AddLabel({ Text = "Enter your key", Size = 15 })
Access:AddKeyBox(function(key)
    print(#key)
end)
```

The callback receives the entered text on Enter or Execute. Your callback handles validation. The example only demonstrates submission. The key field stays out of profiles. You can also pass a table with `Placeholder`, `Default`, `ButtonText` and `Callback`. The returned field supports `Set`, `Submit`, `SetDisabled` and `Destroy`.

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

Right-click a section header to detach it. Use `SetPoppedOut(true)` or `SetPoppedOut(false)` to do this in code. Set `PopOutWidth` and `MaxPopOutHeight` on the section to customize the floating layout.

`Window:AddCustomTab(name)` provides a free-layout `Container`. With `Tab:AddSubTab(name)`, each nested tab can have controls, left and right groupboxes, and its own height limit.

## Notifications

`Window:Notify("Saved")` sizes itself to the title. A description can wrap onto additional lines. Use `ChangeTitle` and `ChangeDescription` on the returned notification to resize it as the message changes. `SetNotifySide` accepts `Left`, `Right`, `TopLeft`, `TopRight`, `BottomLeft` and `BottomRight`.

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

Set `GlobalSearch = true` to show the desktop search field and jump to matching tabs. `Window:Search(query)` also works without the field. Searches include component text and dropdown option labels. Clearing a search restores the previous tab and preserves manually hidden controls.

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
