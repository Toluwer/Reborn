# Control options

[Guides](README.md) | [Methods](api.md#controls) | [Examples](../examples/README.md)

Use an options table with any control factory. Values below describe creation options. Methods are listed in the [API reference](api.md).

## Shared

| Option | Contract |
| --- | --- |
| `Text` | Visible label |
| `Value`, `Default` | Starting value. `Value` takes precedence |
| `Flag`, `Idx` | Stable profile key. `Flag` takes precedence |
| `Callback`, `Func` | Action or value callback. `Callback` takes precedence |
| `Changed`, `Clicked` | Initial OnChanged and OnClick listeners |
| `Width` | Pixels at 1 or above, fractional parent width between 0 and 1. Omit to fill available space |
| `Disabled`, `Visible` | Initial interaction and visibility state |
| `Tooltip` | Hover text. Long text wraps and increases tooltip height |
| `LayoutOrder` | Row order |
| `Icon` | Optional icon name |
| `Risky` | Use the error color for the label |
| `IgnoreConfig` | Exclude the control from saved profiles |

Creation sets initial values without firing application callbacks. Apply state explicitly or load a profile with callbacks after creating controls.

## Toggle and Checkbox

`Value` is a boolean and defaults to false. `Checkbox = true` renders the checkbox style. The callback receives `value`.

```luau
local enabled = section:Toggle("enabled", {
    Text = "Enabled",
    Value = false,
    Callback = function(value)
        print(value)
    end,
})
```

## Slider

| Option | Contract |
| --- | --- |
| `Min`, `Max` | Numeric bounds. Defaults are 0 and 100 |
| `Value` | Starting number, clamped and snapped. Defaults to Min |
| `Step` | Positive increment. Overrides Rounding |
| `Rounding` | Decimal places, 0 through 8. Default 0 |
| `Prefix`, `Suffix` | Value display strings |
| `Format`, `FormatDisplayValue` | Function receiving the number and returning display text |
| `HideMax` | Set false to show the maximum beside the value |
| `Compact` | Reduce row height |
| `Editable`, `AllowRightClickInput` | Set either false to disable typed numeric editing |

Callback receives the snapped number.

## ProgressBar

| Option | Contract |
| --- | --- |
| `Min`, `Max`, `Value` | Bounds and starting value. Defaults 0, 100 and Min |
| `ShowValue` | Show value text unless false |
| `Duration` | Animation seconds, 0 through 2. Default 0.2 |
| `Color` | Optional Color3 fill |
| `Format` | Function receiving `value, fraction`, returning display text |
| `Suffix` | Text appended to the value when Format is omitted |

ProgressBar displays state. It does not produce user input callbacks.

## Input

| Option | Contract |
| --- | --- |
| `Value`, `Placeholder` | Initial and placeholder text |
| `MaxLength` | Maximum Unicode character count |
| `AllowEmpty` | Permit empty text unless false |
| `EmptyReset` | Reset empty input to the configured value when empty text is disallowed |
| `Numeric` | Require a finite numeric string. The value remains a string |
| `Verify`, `VerifyValue` | Function receiving text. Return true to accept |
| `Finished` | True commits on Enter. False enables live callbacks |
| `Live` | Enable callbacks while typing |
| `Debounce` | Delay live callbacks by this many seconds |
| `ClearTextOnFocus` | Clear when focused if true |
| `ClearOnBlur`, `ClearTextOnBlur` | Clear after committing if true |

Callback receives `text, enterPressed`. `input.Text` is the committed string.

## Dropdown

| Option | Contract |
| --- | --- |
| `Options`, `Values` | Ordered choices. `Options` takes precedence |
| `Value` | Selected value, or an array when Multi is true |
| `Multi` | Enable multiple selection. Default false |
| `AllowNull` | Allow clearing a single selection |
| `Placeholder` | Empty selection text. Default `None` |
| `DisabledValues` | Array of disabled choices or map from value to true |
| `KeepDisabledValuePosition` | Retain disabled entries in their original position |
| `Searchable`, `Search` | Enable the filter field |
| `MaxVisibleDropdownItems` | Visible row limit. Default 7, minimum 1 |
| `DragSelect` | Allow mouse dragging across multiple selection choices |
| `Format`, `FormatValue` | Function returning the selected value's display label |
| `FormatListValue` | Function returning menu row labels |
| `Images`, `ValueImages` | Image sources keyed by option value |
| `SpecialType` | `Player` or `Team` for a live game list |
| `ExcludeLocalPlayer` | Omit the local player from a Player list |
| `ShowAvatar`, `EnablePlayerImages` | Show Player thumbnails unless false |

Single selection callbacks receive one value. Multiple selectionion callbacks receive a new array in option order. Use strings or numbers for values that need profile persistence. Insert `reborn:DropdownDivider("Heading")` into Options for groups.

## ColorPicker

| Option | Contract |
| --- | --- |
| `Value` | Color3 or hex. Defaults to the theme accent |
| `Transparency` | Starting transparency, 0 through 1. Including it adds the transparency editor |
| `Resizable` | Allow resizing the popup |

Callback receives `hex, Color3, transparency`. Hex values use `#RRGGBB`.

## Keybind

| Option | Contract |
| --- | --- |
| `Value` | Key name, Enum.KeyCode or combination such as `LeftControl+K` |
| `Mode` | `Always`, `Hold` or `Toggle`. Default Always |
| `Modes` | Allowed modes shown in the mode menu |
| `Modifiers` | Permit modifier combinations |
| `DefaultModifiers` | Modifier array added to the initial key |
| `Whitelist`, `Whitelisted` | Allowed key names or enum values |
| `Blacklist`, `Blacklisted` | Blocked key names or enum values |
| `WhitelistedModifiers`, `BlacklistedModifiers` | Allowed or blocked modifier names |
| `ChangedCallback` | Receives `name, mode` after rebinding |
| `NoUI` | Omit the action from the shortcut panel |
| `MobileButton` | Request a touch action button only in Mobile mode |
| `MobileLabel` | Touch action label. Defaults to Text |
| `SyncToggleState` | For an attached key picker, synchronize the parent toggle |

```luau
enabled:AddKeyPicker({
    Value = "G",
    SyncToggleState = true,
    MobileButton = true,
    MobileLabel = "Enabled",
})
```

## Button

| Option | Contract |
| --- | --- |
| `Text` | Button caption. Default `Button` |
| `Primary` | Use the primary action style |
| `DoubleClick` | Require a second click to confirm |
| `ConfirmText` | Armed caption. Default `Confirm?` |
| `Width` | Shared numeric width or `Auto` to fit its caption |

Callback receives no arguments. `section:Button("Apply", fn)` is the short form.

## Paragraph, Label and Divider

Paragraph and Label accept `Text`, `Size` with default 14, `RichText` and `DoesWrap` which defaults true. Use `section:Label("Text")` for a simple label.

Divider accepts `Text`, `Margin` with default 3, `LeftMargin` and `RightMargin`. Without Text it draws a single line. With Text it sizes the two lines around the caption.

## Row and groups

Row accepts `Gap` with default 10. Add controls to the returned row. Numeric child Width values reserve space and remaining children share the available width.

DependencyBox accepts `Dependencies = { { control, expected }, ... }`. Conditions use equality, array membership for multiple selection values, or a predicate `function(value, control)`.

Tabbox accepts normal group options and exposes `AddTab`. Each inner tab accepts `Name`, `Title`, `Icon`, `IconName`, `Description` and `MaxHeight`.

## Image

| Option | Contract |
| --- | --- |
| `Image` | Bundled photo, local path or encoded bytes |
| `Title`, `Subtitle`, `Meta` | Optional caption fields |
| `Height` | Default 156, maximum 400. Minimum depends on captions |
| `ScaleType` | `Fit`, `Crop`, `Stretch` or Enum.ScaleType. Default Fit |
| `ImageColor3`, `Color` | Color3 tint. Default white |
| `ImageTransparency`, `Transparency` | 0 through 1. Default 0 |
| `ImageRectOffset`, `RectOffset` | Vector2 sprite offset |
| `ImageRectSize`, `RectSize` | Vector2 sprite size |
| `Resolution` | Optional decode resolution |
| `OnLoaded` | Called with the source after loading |
| `OnError` | Called with the error message |
| `Callback` | Called when the image is clicked |

For accepted formats and local video preparation, see [appearance](appearance.md).

## Custom and Viewport

Both accept Height, default 160 and clamped to 32 through 720.

Custom accepts `Instance` or creates a transparent Frame. `Build(instance, control)` initializes it. `SetInstance` detaches the old object without destroying it.

Viewport accepts `Object` or `Model`, `Clone` which defaults true, `Camera`, `Ambient`, `LightColor`, `LightDirection`, `FieldOfView` with default 40, `Yaw` with default 30, `Pitch` with default -12, `AutoFocus` unless false, and `Interactive`. Reborn creates a WorldModel and camera when omitted.

## Video

Video accepts `Video` or `Source`, `Playing` or `AutoPlay`, `Looped`, `Volume`, `OnLoaded`, `OnError`, `Callback` and Height. Playing and Looped default false and Volume defaults zero. OnLoaded and click Callback receive the video control. It uses Roblox VideoFrame and requires a video source the client can play. Local MP4 and WebM background imports use the separate background renderer.

## Background and ThemePicker

Background accepts Text, Source, Image, Value, Images, Fit, Blur, Dim, Opacity, MediaType, OnLoaded, OnError, AllowUserChange, Callback and OnBlur. `AllowUserChange = true` creates the source picker, path field, blur slider and refresh button. Callback receives the source after a user selection. OnBlur receives the blur amount. OnLoaded receives the source.

ThemePicker accepts Text, Value and Callback. Callback receives a preset name or custom color value. Auto and screen picking use the current background where available.
