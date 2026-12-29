# Profiles

[All guides](README.md) | [Themes](appearance.md)

A profile stores control values by flag. Changing a label leaves its saved value intact. Changing the flag creates a new entry.

![Profiles and Themes sections with controls for creating, loading and exporting settings](assets/profiles.png)

## Set up a profile

```luau
local window = Reborn:CreateWindow({
    Title = "Mixer",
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

Create the controls before loading a profile. In **Settings**, name the profile, choose **Create profile**, then **Autoload**. Autosave starts after a save or load makes a profile active. Autoload chooses which profile to open next time.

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

Use 1 to 96 letters, numbers, spaces, hyphens or underscores in profile names. Avoid reserved file names. With no file access, profiles remain available in the same Reborn instance.

| Config option | Purpose |
| --- | --- |
| `Folder` and `SubFolder` | Override the storage path |
| `Ignore = { "query" }` | Skip temporary values |
| `IncludeTheme = false` | Keep the active theme when restoring profiles |
| `LoadDefaultTheme = false` | Skip the saved default theme at startup |
| `Autoload = true` | Schedule startup loading automatically instead of calling `LoadAutoloadConfig()` |

Keep credentials out of profiles. Reborn key boxes ignore flags.
