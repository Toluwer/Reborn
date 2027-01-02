# Controls

[Guides](README.md) | [Options](options.md) | [API](api.md#controls)

```luau
local section = window:Tab("Audio", "volume-2"):Section("Output")

local enabled = section:Toggle("enabled", {
    Text = "Sound",
    Value = true,
    Callback = function(value)
        print(value)
    end,
})

section:Input("name", { Text = "Name", MaxLength = 24 })
section:Slider("volume", { Text = "Volume", Value = 65, Suffix = "%" })
```

The first argument is the saved flag. `Text` is the visible label.

`Set(value)` changes a value silently. `Set(value, true)` also runs its callback.

## Dropdowns

```luau
local tracks = section:Dropdown("tracks", {
    Text = "Tracks",
    Options = { "Music", "Dialogue", "Effects" },
    Multi = true,
    Value = { "Music" },
    Searchable = true,
    Callback = function(values)
        print(table.concat(values, ", "))
    end,
})

tracks:SetOptions({ "Music", "Dialogue", "Ambience" })
```

Single selection returns a value. Multiple selection returns an array.

## Groups and rows

```luau
local mix = section:DependencyBox():SetupDependencies({ { enabled, true } })
mix:Slider("balance", { Text = "Balance", Min = -100, Max = 100 })

local row = section:Row()
row:Button("Mute", function()
    enabled:Set(false, true)
end)
row:Button("Enable", function()
    enabled:Set(true, true)
end)
```

## Colors and shortcuts

```luau
section:ColorPicker("tint", {
    Text = "Tint",
    Value = Color3.fromRGB(59, 130, 246),
    Callback = function(hex, color, transparency)
        print(hex)
    end,
})

enabled:AddKeyPicker({ Value = "G", SyncToggleState = true })

section:Keybind({
    Text = "Solo",
    Value = "F",
    Mode = "Hold",
    MobileButton = true,
    Callback = function(held)
        print(held)
    end,
})
```

Keybind modes are `Always`, `Hold` and `Toggle`.

## Updates

| Method | Effect |
| --- | --- |
| `OnChanged(fn)` | Listen for value changes |
| `OnClick(fn)` | Listen for actions |
| `Observe(fn)` | Listen for all updates, including silent writes |
| `SetDisabled(true)` | Block input |
| `SetVisible(false)` | Hide the row |
| `SetTooltip(text)` | Set hover text |
| `Destroy()` | Remove the control |
