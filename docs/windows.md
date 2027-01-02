# Windows

[Guides](README.md) | [API](api.md) | [Example](../examples/basic.luau)

```luau
local window = reborn:CreateWindow({
    Title = "Editor",
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
    Size = Vector2.new(620, 450),
    ToggleKeybind = "RightShift",
    GlobalSearch = true,
})

local tab = window:Tab("Editor", "settings")
tab:SetColumns(2)

local tools = tab:AddLeftGroupbox("Tools")
local preview = tab:AddRightGroupbox("Preview")
```

Use `Section(name)` to alternate sections between columns.

## Floating sections

```luau
local guide = tab:Section({
    Name = "Color guide",
    PopOutButton = true,
    Width = 240,
    Height = "Auto",
    MaxPopOutWidth = 320,
    MaxPopOutHeight = 380,
})

guide:SetWidth(280)
guide:SetHeight(300)
guide:TogglePoppedOut()
```

`Width` and `Height` size the floating panel. Both accept `"Auto"`. Docked sections fit their column and content.

## Section tabs

```luau
local files = tab:AddLeftTabbox("Files")
files:AddTab("Recent"):Label("No recent files")
files:AddTab("Pinned"):Label("No pinned files")
```

## Common methods

| Call | Effect |
| --- | --- |
| `window:Toggle()` | Show or hide |
| `window:SetCompact(true)` | Collapse the sidebar |
| `window:Search("volume")` | Filter controls |
| `tab:Select()` | Select a tab |
| `tools:Collapse()` | Collapse a section |
| `tools:Expand()` | Expand a section |
| `window:Destroy()` | Remove the window |
