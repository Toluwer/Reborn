# Windows

[All guides](README.md) | [Controls](components.md) | [Full example](../examples/basic.luau)

```luau
local window = Reborn:CreateWindow({
    Title = "Editor",
    Logo = "layers",
    LogoSize = 20,
    Footer = Reborn.Version,
    Size = Vector2.new(680, 460),
    ToggleKeybind = "RightShift",
    AutoScale = true,
    GlobalSearch = true,
    EnableSidebarResize = true,
    EnableCompacting = true,
})
```

The picker offers Desktop and Mobile. Minimize folds it into the title bar. Restore brings the choices back. Close removes the window before a device is selected.

After selection, `window.DeviceMode` is `"desktop"` or `"mobile"`. Desktop uses a sidebar and a resize handle. Mobile uses a horizontal tab bar.

Use `ToggleKeybind` or `ToggleKey` to hide and reopen the window. Both accept `"Right Shift"`, `"RightShift"` or `Enum.KeyCode.RightShift`. Set `ToggleKeybind = false` if your script handles the shortcut.

## Title logo

Use `Logo` or `Icon` to place an image before the title. Both accept a Lucide name, Roblox asset ID or local image path. Set `LogoSize` or `IconSize` from 12 to 24 pixels.

To try the [Reborn logo](assets/reborn.png), save it as `Reborn-logo.png` in your executor workspace and set `Logo = "Reborn-logo.png"`.

## Split a tab

```luau
local editor = window:Tab("Editor", "sliders-horizontal")
editor:SetColumns(2)
local tools = editor:Section("Tools")
local preview = editor:Section("Preview")

local snap = tools:Toggle({ Text = "Snap to grid", Value = true })
preview:Label("Select an object to preview it.")
```

Sections alternate between columns. Use `editor:AddLeftGroupbox("History")` or `editor:AddRightGroupbox("Details")` to choose a side.

### Tabs inside a section

```luau
local files = editor:AddLeftTabbox("Files")
local recent = files:AddTab("Recent")
local pinned = files:AddTab("Pinned")
recent:Label("No recent files")
pinned:Label("No pinned files")
```

| Action | Call |
| --- | --- |
| Select a page | `editor:Select()` |
| Hide or reveal a tab | `editor:Hide()` or `editor:Show()` |
| Set the tab order | `editor:SetOrder(2)` |
| Collapse or expand a section | `tools:Collapse()` or `tools:Expand()` |
| Detach or dock a section | `tools:TogglePoppedOut()` |
| Limit section height | `tools:SetMaxHeight(240)` |
| Filter controls | `window:Search("grid")` |
| Clear the filter | `window:Search("")` |

## Window controls

| Method | Effect |
| --- | --- |
| `SetTitle(text)`, `SetFooter(text)` | Change the header or footer |
| `SetCompact(true)` | Use an icon sidebar |
| `SetSidebarWidth(180)` | Change the desktop sidebar width |
| `SetDPIScale(110)` | Set the scale to 110% |
| `SetAutoScale(true)` | Fit the window to the viewport |
| `SetSnapping(true)` | Snap the window when dragging |
| `Minimize()`, `Toggle()`, `IsVisible()` | Manage window visibility |
| `AddCleanup(fn)` | Run a function when the window is destroyed |
| `Destroy()` | Remove the window and its controls |

Set `DestroyOnClose = true` if closing should end the session. Otherwise the menu shortcut can reopen a closed window.

## Confirm an action

```luau
tools:Button("Reset tools", function()
    window:Dialog({
        Title = "Reset tools?",
        Description = "This turns grid snapping back on.",
        FooterButtons = {
            Cancel = { Title = "Cancel", Order = 1 },
            Reset = {
                Title = "Reset",
                Order = 2,
                Variant = "Destructive",
                Callback = function()
                    snap:Set(true, true)
                end,
            },
        },
    })
end)
```

## Notifications and panels

```luau
window:SetNotifySide("BottomRight")
window:Notify("Editor", "The shortcut panel is open.")

local shortcuts = window:KeybindMenu()
shortcuts:SetVisible(true)
```

Use `window:ContextMenu(host)` for a menu attached to a GUI object. Use `window:CreateLoading({ Title = "Loading", TotalSteps = 3 })` for work with several steps. Update it with `SetMessage` and `SetCurrentStep`, then call `Destroy`. The [Window tab example](../examples/basic.luau) includes retry and close actions.
