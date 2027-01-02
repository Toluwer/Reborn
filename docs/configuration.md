# Profiles

[All guides](README.md) | [Themes](appearance.md)

![Profiles](assets/settings.png)

## Set up a profile

```luau
local window = reborn:CreateWindow({
    Title = "Mixer",
    Icon = game:HttpGet("https://raw.githubusercontent.com/Toluwer/Reborn/main/docs/assets/reborn.png"),
    Theme = "Purple",
    Config = {
        Id = "Mixer",
        AutoSave = true,
        Order = { "sound", "volume" },
    },
})

local output = window:Tab("Output", "volume-2"):Section("Audio")
output:Toggle("sound", { Text = "Sound", Value = true })
output:Slider("volume", { Text = "Volume", Value = 65, Suffix = "%" })

local settings = window:Tab("Settings", "settings")
settings:SetColumns(2)
window:ConfigSection(settings)
window:ThemeSection(settings)
window:LoadAutoloadConfig()
```

## Save and load in code

```luau
local ok, reason = window:SaveConfig("Headphones")
if ok then
    window.Config:SaveAutoloadConfig("Headphones")
else
    warn(reason)
end
```

| Call | Result |
| --- | --- |
| `window.Config:Current()` | Active name, or nil |
| `window:ListConfigs()` | Available profile names |
| `window:LoadConfig("Headphones", true)` | Restore values and run callbacks. Returns the values or nil and an error. |
| `window.Config:SetAutoSave(false)` | Stop automatic writes |
| `window.Config:DeleteAutoLoadConfig()` | Clear the startup choice and keep the file |
| `window:DeleteConfig("Headphones")` | Remove the saved profile |
| `window:GetConfig()` | Read a table of flagged values |
| `window:SetConfig(values, true)` | Apply a table and run callbacks |
| `window:ExportConfig()` | Encode the current profile as JSON |
| `window:ImportConfig(json, true)` | Apply JSON to the current controls |

Manual loads are silent by default. `LoadAutoloadConfig()` runs callbacks by default. Use `Order` when one callback depends on another. Unlisted controls follow creation order.

## Storage

The default path is `reborn/<Id>/<name>.json`. Check `window.Config.Directory` for the folder and `window.Config.Persistent` for disk support.

| Config option | Purpose |
| --- | --- |
| `Folder` and `SubFolder` | Override the storage path |
| `Ignore = { "query" }` | Skip temporary values |
| `IncludeTheme = false` | Keep the active theme when restoring profiles |
| `LoadDefaultTheme = false` | Skip the saved default theme at startup |
| `Autoload = true` | Schedule startup loading automatically instead of calling `LoadAutoloadConfig()` |

`SaveConfig(name)` overwrites an existing profile with that name. The profile UI separates Create profile from Save. Autosave writes the active profile after a short batch delay and flushes pending changes on cleanup. It starts only after a successful save or load.

## Config manager reference

`window.Config` and `widget.Config` expose the same manager.

| Method | Contract |
| --- | --- |
| `SetFolder(path)`, `SetSubFolder(name)` | Change storage location and clear the active profile |
| `SetIgnoreIndexes(flags)` | Exclude an array of flags or a flag to boolean map |
| `SetLoadingOrder(flags)` | Set callback restore order. Pass false to clear it |
| `SetLoadingOrder(true, flags)` | Compatibility form of the same operation |
| `IgnoreThemeSettings()` | Stop including palettes in exports and restores |
| `Current()` | Active profile name or nil |
| `Save(name?)` | Save or overwrite. Return success and an optional error |
| `Load(name?, fire?)` | Restore. Return values or nil and an error. Silent by default |
| `Delete(name?)` | Delete a saved profile. Return success and an optional error |
| `RefreshConfigList()` | Return names, plus an error if listing failed |
| `SaveJSON()` | Return encoded current state or nil and an error |
| `LoadJSON(json, fire?)` | Restore exported JSON or a plain values table encoded as JSON |
| `SetAutoSave(boolean)` | Enable or disable saving changes to the active profile |
| `GetAutoloadConfig()` | Return the saved startup profile name or nil |
| `SaveAutoloadConfig(name)` | Choose an existing profile for startup |
| `DeleteAutoLoadConfig()` | Remove that startup choice |
| `LoadAutoloadConfig(fire?)` | Restore the startup profile. Runs callbacks unless false |
| `BuildConfigSection(target)` | Add profile management controls to a tab or container |
| `SetDefaultTheme(name?)`, `GetDefaultTheme()` | Store or read the separate startup palette name |
| `ThemeStore()` | Return the palette store with Read, Write, Delete and List methods |

Serialized values include booleans, finite numbers, strings, multiple selection arrays, color state and keybind state. Image controls save their source. Rows, labels, buttons, key fields and controls with IgnoreConfig are excluded.
