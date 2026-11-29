# Configuration

[Documentation](README.md) · [Components](components.md) · [Widgets](widgets.md)

Windows and widgets use the same profile API. Assign a unique, nonempty string `Flag` to each supported component whose value should be stored.

## Saving and loading

```lua
local Widget = Reborn:CreateWidget({
    Title = "Preferences",
    Id = "preferences",
})

local Enabled = Widget:Toggle({
    Text = "Enabled",
    Value = false,
    Flag = "enabled",
})

local Volume = Widget:Slider({
    Text = "Volume",
    Min = 0,
    Max = 100,
    Value = 50,
    Flag = "volume",
})

if Widget:SaveConfig("default") then
    print("Saved")
end

local loaded = Widget:LoadConfig("default")
if loaded then
    print(Enabled.Value, Volume.Value)
end
```

Create the components before loading a profile. Loading restores only flags that already exist.

## Methods

These methods are available on both a window and a widget.

| Method | Return | Description |
| --- | --- | --- |
| `GetConfig()` | table | Snapshot of supported flagged values. |
| `SetConfig(values)` | nil | Apply matching values silently. |
| `SaveConfig(name?)` | boolean | Encode and store the current snapshot. |
| `LoadConfig(name?)` | table or nil | Decode a saved profile, apply its values, and return the decoded table. |
| `DeleteConfig(name?)` | boolean | True if an existing profile was removed; false if missing or removal failed. |
| `ListConfigs()` | array of strings | Sorted, deduplicated profile names. |

The default profile name is "default".

## Value types

| Component | Saved value |
| --- | --- |
| Toggle | Boolean |
| Slider | Number |
| ProgressBar | Number |
| Dropdown | String, boolean or finite number; array of those types in multi mode |
| Keybind | Binding name |
| ColorPicker | Hexadecimal color string |
| Input | String |
| Image | Image content string |
| List | Selected one-based index, or false for no selection |

Button, Paragraph and Row do not save a value themselves. Supported child controls inside a row can still be saved.

Hidden and disabled components are included. Destroyed components are not. Duplicate flags overwrite one another, so keep each flag unique within a window or widget.

## In-memory snapshots

Profiles are not required to transfer settings.

```lua
local values = Widget:GetConfig()

Widget:SetConfig({
    enabled = true,
    volume = 75,
})

Widget:SetConfig(values)
```

Restoring settings does not invoke component callbacks. Update application state explicitly after loading if it depends on those callbacks. Missing keys leave current values unchanged; invalid values are ignored by the applicable restore method. The list is stored by index rather than by item identity, so populate its items in the same order before restoring selection.

## Storage

The implementation uses the following directory scheme:

```text
reborn/
    Preferences/
        default.json
    Widget-preferences/
        default.json
```

Window profiles use the initial title. Widget profiles use "Widget-" followed by the initial ID or title. Names are sanitized to letters, digits, underscores and hyphens; other characters become hyphens. Names that sanitize identically share a path.

When supported file access is available, profiles are written as JSON. Otherwise, saves are retained in memory for the current library instance. A failed disk write reports false; it is not silently converted into an in-memory save.

Memory profiles do not survive reloading the library. Disk listing and deletion depend on the corresponding filesystem functions being available.

## Scope

Configuration saves component values only. It does not persist window or widget position, size, collapsed state, theme, lists of options, or application-owned data. Keep those separately if required.
