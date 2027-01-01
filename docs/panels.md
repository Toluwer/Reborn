# Panels and overlays

[Guides](README.md) | [API](api.md)

Panels belong to a window and are destroyed with it. Panel containers accept the same control factories as sections.

## Floating panels

```luau
local panel = window:DraggableMenu("Tools", {
    Width = 240,
    Position = UDim2.fromOffset(40, 100),
})
panel:Button("Close", function()
    panel:SetVisible(false)
end)
```

Panel options are Width, Height, MaxWidth, Position, Parent and ZIndex. Height defaults to fitting the content. Methods are `Resize()`, `SetWidth(number)`, `SetHeight(number?)`, `SetMaxWidth(number?)`, `SetVisible(boolean)` and `Destroy()`. Read Frame, Rows, Container, Visible and Destroyed.

| Window method | Contract |
| --- | --- |
| `DraggableMenu(title, options?)` | Panel with a draggable heading |
| `DraggableLabel(textOrOptions)` | Draggable text badge. Options include Text, Icon, IconSize, Position and Callback |
| `DraggableImageButton(icon, size, fn)` | Draggable image action |
| `MakeDraggable(frame, handle?, section?)` | Attach dragging and return its connection |
| `MakeResizable(frame, handle, callback?)` | Attach resizing. Callback receives UDim2 size |
| `SetWatermark(text)` | Create or update the watermark badge |
| `SetWatermarkVisibility(boolean)` | Show or hide the watermark |

A draggable label provides `SetText`, `SetVisible`, `SetIconPosition`, `SetIcon`, `SetIconSize` and `Destroy`.

## Context menus

`window:ContextMenu(host, { Width = 210, ActiveCallback = fn })` opens on right-click of host. Pass nil for a menu opened by your script. ActiveCallback receives whether the menu is open.

The result has panel methods plus `Open(Vector2?)`, `Close()`, `Toggle()`, `SetPosition(UDim2)` and `SetSize(Vector2)`. Open defaults to the mouse position and clamps the panel to the viewport.

## Shortcut panel

`window:KeybindMenu()` returns the existing shortcut panel or creates one. It lists keybinds without NoUI. It supports `Refresh()`, `SetCollapsed(boolean)`, `ToggleCollapsed()`, `SetVisibilityControl(boolean)`, `SetSettingsOpen(boolean)`, `ToggleSettings()` and `RefreshSettings()`, plus panel methods.

## Dialogs

```luau
local dialog = window:Dialog({
    Title = "Reset?",
    Description = "Restore default values.",
    FooterButtons = {
        Cancel = { Title = "Cancel", Order = 1 },
        Reset = {
            Title = "Reset",
            Variant = "Destructive",
            Order = 2,
            Callback = function(dialog, id)
                print(id)
            end,
        },
    },
})
```

Options are Title, Description, Icon, Width with default 364, TitleColor, DescriptionColor, AutoDismiss and OutsideClickDismiss. The last two default true. FooterButtons is keyed by button ID. Without it, a Close button is added.

Each footer button accepts Title, Variant, Order, WaitTime and Callback. Variant is Primary, Destructive or the default style. WaitTime disables the action for a countdown. Return false from Callback to keep the dialog open.

Dialog methods are `SetTitle(text)`, `SetDescription(text)`, `AddFooterButton(id, options)`, `SetButtonDisabled(id, boolean)`, `SetButtonOrder(id, number)`, `RemoveFooterButton(id)`, `Dismiss()` and `Destroy()`. `AddDialog` aliases Dialog. Opening a new dialog replaces the old one.

## Loading screen

```luau
local loading = window:CreateLoading({ Title = "Loading", TotalSteps = 3 })
loading:SetMessage("Reading settings")
loading:SetCurrentStep(1)
loading:ShowErrorPage("Could not read settings", {
    { Title = "Retry", Callback = function() loading:Continue() end },
    { Title = "Close", Callback = function() loading:Destroy() end },
})
```

Options are Title, Message, Description, Icon, IconSize, TotalSteps, CurrentStep, LoadingIcon, LoadingIconTweenTime, LoadingIconColor, WindowWidth, WindowHeight, WindowErrorHeight, ContentWidth, SidebarWidth, ShowSidebar and AlwaysOnTop. Defaults include one total step, step zero, loader icon, 1.2 second rotation, width 380 and sidebar width 174.

| Method | Contract |
| --- | --- |
| `SetMessage(text)`, `SetDescription(text)` | Update content |
| `SetCurrentStep(number)`, `SetTotalSteps(number)` | Update progress. Steps clamp between zero and total |
| `SetLoadingIcon(value)`, `SetLoadingIconColor(Color3)` | Change the spinner |
| `SetLoadingIconTweenTime(seconds)` | Set rotation period, minimum 0.05 |
| `SetWindowHeight(number?)`, `SetWindowWidth(number)` | Set main dimensions |
| `SetContentWidth(number)`, `SetSidebarWidth(number)` | Set split dimensions |
| `ShowSidebarPage(boolean)` | Show or hide Sidebar |
| `SetErrorMessage(text)`, `SetErrorButtons(array)` | Configure error content |
| `ShowErrorPage(text, buttons?)` | Show the error view |
| `Continue()` | Return to progress |
| `UpdateLayout()` | Recalculate split placement |
| `Dismiss()`, `Destroy()` | Remove the screen |

Add controls to `loading.Sidebar` or `loading.Content`. Opening another loading screen replaces the old one.

## Notifications

```luau
local notice = window:Notify({
    Title = "Export",
    Description = "Preparing files",
    Type = "info",
    Persist = true,
})
notice:ChangeStep(1, 3)
notice:ChangeDescription("Finished")
notice:Destroy()
```

Notification options include Title, Description, Type, Time, Duration, Persist, Icon, IconColor, BigIcon, Steps, SoundId and Volume. Type is info, success or error. Duration defaults to 3.6 seconds. Persist prevents automatic expiry. Steps enables progress with that total. Methods are `ChangeTitle(text)`, `ChangeDescription(text)`, `ChangeStep(step, total)` and `Destroy()`. The library uses its internal Resize function when content changes.

## Cursor

Use `ShowCustomCursor = true` in window options or `window.Cursor:SetEnabled(true)`. `UnlockMouseWhileOpen = true` releases a locked desktop cursor while the window is visible, then restores its previous state.

Cursor methods are `ChangeIcon(icon)`, `ChangeIconColor(Color3)`, `ChangeCrossColor(Color3)`, `ChangeIconSize(pixels)`, `ResetIcon()`, `ResetCross()` and `ResetCursor()`. Size clamps from 4 to 128. ResetIcon returns to a cross. ResetCross restores theme color and size 18.

Library aliases are `ChangeCursorIcon`, `ChangeCursorIconColor`, `ChangeCursorIconSize`, `ChangeCursorCrossColor`, `ResetCursorIcon`, `ResetCursorCross` and `ResetCursor`. They target the latest window. The custom cursor is hidden in Mobile mode.
