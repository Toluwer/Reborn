# Windows

[All guides](README.md) | [Full API](api.md) | [Panels](panels.md) | [Full example](../examples/basic.luau)

```luau
local window = reborn:CreateWindow({
    Title = "Editor",
    Icon = "layers",
    IconSize = 20,
    Footer = reborn.Version,
    Size = Vector2.new(620, 450),
    ToggleKeybind = "RightShift",
    AutoScale = true,
    GlobalSearch = true,
})
```

The picker offers Desktop and Mobile. Minimize folds it into the title bar. Restore brings the choices back. Close removes the window before a device is selected.

After selection, `window.DeviceMode` is `"desktop"` or `"mobile"`. Drag the bottom right corner to resize up to 620 by 450. On desktop, drag the sidebar edge to change its width. Mobile uses a horizontal tab bar.

`Footer` stays at the bottom left when you collapse the sidebar. Hover to read the full text.

Use `ToggleKeybind` or `ToggleKey` to hide and reopen the window. Both accept `"Right Shift"`, `"RightShift"` or `Enum.KeyCode.RightShift`. Set `ToggleKeybind = false` if your script handles the shortcut.

## Title icon

Set `Icon` to a Lucide name, local file path, image bytes or a Roblox asset ID. Set `IconSize` from 12 to 24 pixels. The [basic example](../examples/basic.luau) uses the Reborn PNG.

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

Set `PopOutButton = true` to show a pop-out icon on the right of a section header. Click it to detach the section. Click the dock icon to return it. Long headings truncate before the header controls.

```luau
local preview = editor:Section({ Name = "Preview", PopOutButton = true })
local tools = editor:Section({ Name = "Tools", PopOutButton = false })
tools:SetPopOutButtonVisible(true)
```

`PopOutButton` defaults to `false`. Set `PopOutEnabled = false` to disable detaching the section.

`Width` and `Height` set the popped-out panel size in pixels. Height includes its header and padding. Content scrolls when it exceeds the panel height. Inside the main window, sections always fill their column width and fit their content height.

```luau
local guide = editor:Section({ Name = "Color guide", Width = 240, Height = 300, PopOutButton = true })
guide:SetWidth(260)
guide:SetHeight(320)
guide:SetWidth("Auto")
guide:SetHeight("Auto")
guide:SetMaxPopOutWidth(320)
guide:SetMaxPopOutHeight(380)
```

Both pop-out sizes default to `"Auto"`. Automatic width follows the section's column with room for panel padding. Automatic height fits the content. `SetWidth()` and `SetHeight()` update these pop-out sizes.

`SetMaxPopOutWidth(320)` caps fixed or automatic width. Pass `nil` to remove the cap. The creation option is `MaxPopOutWidth`. `SetPopOutWidth()` remains an alias for older scripts.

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
