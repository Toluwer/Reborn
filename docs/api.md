# API reference

[Guides](README.md) | [Control options](options.md) | [Panels](panels.md)

Call instance methods with `:`. Provider factories under `reborn.KeyVerifier` use `.`. Examples assume the library is loaded as `reborn`.

## Library

| Member | Contract |
| --- | --- |
| `Version` | Build version string |
| `CreateWindow(options)` | Returns a window |
| `CreateWidget(options)` | Returns a floating control container |
| `CreateKeyWindow(options)` | Returns the separate verification window. See [key windows](keys.md) |
| `Unload()`, `Destroy()` | Destroy all windows, widgets and library notifications |
| `OnUnload(fn)` | Register a library cleanup callback |
| `GiveSignal(connection)` | Register a connection for disconnect on unload and return it |
| `SafeCallback(fn, ...)` | Return `ok, result`. Warn on failure, or notify if `NotifyOnError` is true |
| `Window`, `Cursor`, `Options`, `Toggles` | Active window, cursor and flag registries. Prefer the owning window for multiple windows |
| `Theme`, `Themes`, `ThemeNames` | Default palette, preset accent map and ordered preset names |
| `NotificationsEnabled` | Set false to suppress new notifications |
| `Notify(options)`, `Notify(title, descriptionOrSeconds)` | Notify through the latest window or a standalone layer |
| `NotifySide` | Default placement for new notification layers |
| `ForceCheckbox` | Set true before creating toggles to render them as checkboxes |

## Window options

| Option | Type and behavior |
| --- | --- |
| `Title`, `Footer` | Strings. Default title is `reborn` |
| `Icon`, `IconSize` | Title image source and size, clamped to 12 through 24 pixels |
| `Size` | Vector2 or offset UDim2. Default and maximum desktop size is 620 by 450 |
| `Position` | UDim2 position. Otherwise the window starts centered |
| `Theme` | Preset name, hex, Color3 or palette table |
| `Parent` | Optional GUI container. Otherwise Reborn resolves an executor container |
| `ToggleKeybind`, `ToggleKey` | Key name, Enum.KeyCode or false. `ToggleKeybind` takes precedence. Default is RightShift |
| `AutoScale` | Fits the interface to the viewport unless false |
| `GlobalSearch` | Enables search across tabs when true |
| `Compact` | Starts the desktop sidebar collapsed when true |
| `Center`, `AutoShow` | Center a custom position when true. Set AutoShow false to start hidden after device selection |
| `SidebarCompacted` | Alias for Compact |
| `Animations`, `TabTransitionTime`, `TabSwipeOffset`, `TabSwipeFrom` | Initial motion options. Swipe direction is left, right, up or down |
| `Snapping`, `SnapDistance`, `SnapMargin` | Initial drag snapping options |
| `AlwaysOnTop`, `CornerRadius`, `Font` | Initial display priority, radius and Font or Enum.Font |
| `NotifySide`, `BackgroundImage` | Initial notification placement and background source |
| `SearchbarSize` | Search field width |
| `ShowCustomCursor`, `UnlockMouseWhileOpen` | Desktop cursor options |
| `MinSidebarWidth`, `MinContainerWidth` | Sidebar resize limits. Defaults are 112 and 275 |
| `SidebarCompactWidth`, `SidebarCollapseThreshold` | Compact width and drag threshold. Defaults are 60 and 86 |
| `DisableCompactingSnap` | Disables automatic compacting while resizing the sidebar |
| `DestroyOnClose` | Destroys instead of closing when true |
| `Background` | Background controller options. See [appearance](appearance.md) |
| `Config` | Profile options. See [profiles](configuration.md) |

## Window methods

| Method | Contract |
| --- | --- |
| `Tab(name, icon, description, order)` | Create a tab. Also accepts a tab options table |
| `AddTab(...)` | Alias of `Tab` |
| `AddCustomTab(...)` | Create a tab without the automatic page list layout |
| `AddKeyTab(name, icon, description, order)` | Create a centered page that accepts controls directly |
| `SetTitle(text)`, `ChangeTitle(text)` | Update the title |
| `SetFooter(text)` | Update footer text. An empty string hides it |
| `SetVisible(boolean)` | Show or hide the window |
| `Toggle(boolean?)` | Toggle visibility, or set it explicitly |
| `IsVisible()` | Return whether the window is shown |
| `Minimize()` | Fold the window into its restore pill |
| `SetDPIScale(percent)` | Set interface scale using a percentage |
| `SetAutoScale(boolean)` | Enable viewport fitting |
| `SetCompact(boolean)`, `IsSidebarCompacted()` | Set or read compact desktop navigation |
| `SetSidebarWidth(pixels)`, `GetSidebarWidth()` | Resize or read the desktop sidebar |
| `SetSnapping(enabled, distance?, margin?)` | Enable drag snapping. Defaults are 12 and 8 pixels |
| `SetCornerRadius(pixels)` | Change window corner radii |
| `SetAlwaysOnTop(boolean)` | Change GUI display priority |
| `SetAnimations(enabled, duration?, offset?, direction?)` | Set motion options. Direction is left, right, up or down |
| `SetFont(font)` | Apply a Font or Enum.Font. Return false for another type |
| `Search(text)` | Filter controls. Empty text clears the filter |
| `UpdateDependencyBoxes()` | Reevaluate dependency groups |
| `RefreshTitleSize()` | Refresh title sizing after custom changes |
| `ShowTabInfo(name, description)`, `HideTabInfo()` | Control the tab information display |
| `SetTheme(value)` | Apply a preset, color or palette |
| `ThemeSection(target)` | Add the theme editor and return its section |
| `SetBackground(options)`, `Background(options)` | Configure and return the window background controller |
| `SetBackgroundImage(source)` | Set the background source |
| `Appearance(profile)` | Add the Background tab. Return its control and tab |
| `GetControl(flag)` | Find a flagged control |
| `GetConfig()`, `SetConfig(values, fire?)` | Read or apply control values |
| `SaveConfig(name)`, `LoadConfig(name, fire?)`, `DeleteConfig(name)` | Save, restore or delete a profile |
| `ListConfigs()`, `ExportConfig()`, `ImportConfig(json, fire?)` | List profiles or share values |
| `LoadAutoloadConfig()`, `ConfigSection(tab)` | Restore startup settings or add profile controls |
| `Tooltip(host, text)` | Attach a tooltip. Returns an object with `Set(text)` and `Destroy()` |
| `Notify(title, description)` | Create a notification. Also accepts an options table |
| `SetNotifySide(side)` | `TopLeft`, `TopRight`, `BottomLeft` or `BottomRight` |
| `UpdateNotificationPositions(snap)` | Relayout notifications |
| `AddCleanup(fn)`, `OnUnload(fn)` | Register window cleanup |
| `Destroy()` | Remove the window, controls, floating panels and connections |

Read `window.Gui`, `window.MainFrame`, `window.Tabs`, `window.ActiveTab`, `window.Theme`, `window.DeviceMode`, `window.Controls` and `window.Toggles`. `DeviceMode` is nil until selection, then `desktop` or `mobile`.

## Tabs and sections

`window:Tab({ Name = "Editor", Icon = "settings", Description = "Tools", Order = 1 })` is the table form. Tab methods return the created container when creating content.

| Tab method | Contract |
| --- | --- |
| `Select()` | Make this the active tab |
| `SetVisible(boolean)`, `Show()`, `Hide()` | Control tab visibility |
| `SetOrder(number)` | Change navigation order |
| `SetTooltip(text)` | Change the navigation tooltip |
| `UpdateTabInfo()` | Refresh the selected tab information |
| `SetColumns(count)` | Use one or two columns |
| `RefreshSides()` | Recalculate column placement |
| `Section(name, icon?)` | Add a section. Also accepts section options |
| `AddGroupbox(options, side?)` | Add a section on the requested side |
| `AddLeftGroupbox(name)`, `AddRightGroupbox(name)` | Add a section in a specific column |
| `AddTabbox(options, side?)` | Add a section containing internal tabs |
| `AddLeftTabbox(options)`, `AddRightTabbox(options)` | Add a tabbox in a specific column |
| `AddSubTab(name, icon?)` | Add a subpage with section methods |
| `UpdateWarningBox(value)` | Update the tab warning display |
| `AddProviders(options)` | Add provider link cards |
| `AddKeyBox(optionsOrCallback)` | Add a key field |
| `Destroy()` | Remove the tab and its content |

| Section option | Contract |
| --- | --- |
| `Name`, `Title`, `Text`, `Badge`, `Icon`, `IconName`, `Description` | Header content. Name takes precedence over Title and Text |
| `Collapsed`, `Visible` | Initial collapsed and visible state |
| `MaxHeight` | Docked section content height cap |
| `DisableCollapsing` | Prevent header collapse |
| `PopOutEnabled` | Detaching is enabled unless false |
| `DisablePopOut` | Compatibility option to disable detaching |
| `PopOutButton` | Show the header detach button. Default false |
| `Width`, `Height` | Popped panel dimensions, number or `Auto`. Both default to `Auto` |
| `PopOutWidth` | Compatibility option for popped width when Width is omitted |
| `MaxPopOutWidth`, `MaxPopOutHeight` | Optional limits on popped dimensions |

Docked sections fill their column and fit their content. `Width` and `Height` only set the popped panel size.

Assign `section.BeforePopOut` and `section.AfterPopOut` to observe detaching or docking. Each receives true for detaching and false for docking.

| Section method | Contract |
| --- | --- |
| `SetCollapsed(boolean, immediate?)` | Change collapsed state, optionally without animation |
| `ToggleCollapsed()`, `Collapse()`, `Expand()`, `IsCollapsed()` | Collapse controls |
| `SetText(text)`, `SetDescription(text)` | Update header content |
| `SetVisible(boolean)`, `Show()`, `Hide()` | Control section visibility |
| `SetOrder(number)` | Change layout order |
| `SetMaxHeight(pixels?)` | Set or remove the content height cap |
| `Resize(instant?)` | Refresh content height |
| `SetPoppedOut(boolean, position?)`, `TogglePoppedOut()` | Detach or dock the section |
| `SetPopOutButtonVisible(boolean)` | Show or hide the header button |
| `SetWidth(value)`, `SetPopOutWidth(value)` | Set popped width to pixels or `Auto` |
| `SetHeight(value)` | Set popped height to pixels or `Auto` |
| `SetMaxPopOutWidth(pixels?)`, `SetMaxPopOutHeight(pixels?)` | Set or clear popped size limits |
| `RefreshPopOutPlaceholder()` | Refresh its docked placeholder after custom changes |
| `Destroy()` | Remove the section |

A tabbox exposes `AddTab(name, icon?, maxHeight?)` and alias `Tab`. Each returned page accepts controls and has `Select`, `Show`, `Hide`, `SetMaxHeight` and `Destroy`. Read the tabbox's `Tabs`, `ActiveTab` and `Group`.

## Controls

Sections, widgets, dependency boxes and panel containers share the control factories. Each factory also has an `Add` alias, such as `Slider` and `AddSlider`.

Use `section:Slider("volume", options)` to set a stable flag, or `section:Slider(options)` without one. `Flag` in options overrides the first argument. `Default` is an alias for `Value`, and `Values` for dropdown `Options`.

Factories are `Label`, `Paragraph`, `Button`, `Toggle`, `Checkbox`, `Input`, `Slider`, `Dropdown`, `ColorPicker`, `Keybind`, `ProgressBar`, `Image`, `ThemePicker`, `Row`, `Background`, `DependencyBox`, `Tabbox`, `Custom`, `Viewport`, `Video` and `Divider`.

`AddTextbox` aliases Input. `AddKeyPicker` aliases Keybind. `AddDependencyGroupbox` aliases DependencyBox. `AddUIPassthrough` aliases Custom. Rows omit nested Row, Background and ThemePicker factories.

### Shared control methods

| Method or field | Contract |
| --- | --- |
| `Set(value, fire?)` | Set the value silently unless fire is true |
| `SetValue(value, fire?)` | Compatibility setter that fires callbacks unless fire is false. Some controls provide their own form below |
| `OnChanged(fn)` | Listen for callback value changes. Returns an unsubscribe function |
| `OnClick(fn)` | Listen for actions. Returns an unsubscribe function |
| `Observe(fn)` | Observe all updates, including silent writes. Receives the control. Returns an unsubscribe function |
| `SetText(text)` | Change the control label where supported |
| `SetDisabled(boolean)`, `SetEnabled(boolean)` | Block or allow input |
| `SetVisible(boolean)` | Hide or show the row |
| `SetTooltip(text)` | Update hover text |
| `AddColorPicker(options)`, `AddKeyPicker(options)`, `AddButton(options)` | Attach an inline addon |
| `AddSettings(options?)` | Add a gear menu or options group. Default menu width is 252 |
| `UpdateAddons()` | Reposition attached addons |
| `Destroy()` | Remove the control and its listeners |
| `Type`, `Flag`, `Value`, `Visible`, `Disabled`, `Destroyed` | Control state. Input also exposes committed `Text` |

`Set` has individual control exceptions. Paragraph changes text, ProgressBar's second argument controls animation, and Background selects a source. See the tables below.

The options group returned by AddSettings has Open, Close and ToggleOpen when it uses an inline group. A floating settings menu has the context menu methods.

### Value controls

| Control | Methods and values |
| --- | --- |
| Toggle and Checkbox | `Set(boolean, fire?)`. Callback receives a boolean |
| Slider | `Set(number, fire?)`, `SetRange(min, max)`, `SetMin(number)`, `SetMax(number)`, `SetPrefix(text)`, `SetSuffix(text)`. Values clamp and snap to the configured step |
| Input | `Set(text, fire?)`, `SetPlaceholder(text)`. Callback receives `text, enterPressed`. Invalid writes return false |
| Button | `Set(text)`, `SetText(text)`, `SetSelected(boolean)`. Callback has no arguments |
| Paragraph and Label | `Set(text)`. Text height follows wrapping |
| ProgressBar | `Set(number, animate?)`, `SetRange(min, max)`, `SetText(text)`, `SetColor(Color3)`. It displays values without an input callback |
| ThemePicker | `Set(value, fire?)`, `Get()`, `Pick()`. Selects a preset, custom color, Auto or screen color. Callback receives the selected theme value |
| DependencyBox | `SetupDependencies({ { control, expected }, ... })`. Every condition must match. `expected` may be a predicate receiving `value, control` |

### Dropdown

| Method | Contract |
| --- | --- |
| `Set(value, fire?)` | Single value or selected value array for Multi |
| `SetOptions(values, rebuild?)`, `SetValues(values, rebuild?)` | Replace choices and retain valid selections |
| `GetValues()` | Return the option list |
| `GetActiveValues()` | Return the selection as an array |
| `AddValues(values)` | Add unique choices |
| `SetDisabledValues(values)`, `AddDisabledValues(values)` | Replace or extend unavailable choices |
| `SetValueImages(map)`, `AddValueImages(map)` | Replace or extend images keyed by option value |
| `SetDragSelect(boolean)` | Enable multiple selection mouse dragging |
| `Open()`, `Close()`, `Search(text)` | Manage and filter the menu |
| `RecalculateListSize()`, `RefreshPool()` | Refresh menu geometry or recycled rows after custom changes |

### ColorPicker

| Method or field | Contract |
| --- | --- |
| `Set(colorOrHex, fire?)` | Set a Color3 or hex color |
| `SetTransparency(number, fire?)` | Set transparency from 0 to 1 |
| `SetValueRGB(color, transparency?)` | Set RGB and optional transparency, firing the callback |
| `SetHSV(h, s, v, fire?)` | Set HSV components from 0 to 1 |
| `SetValue(value, amount?)` | Compatibility setter for a color or HSV array with optional transparency |
| `SetHSVFromRGB(Color3)` | Refresh HSV from RGB |
| `Copy()`, `Paste(value?)` | Copy or paste color data |
| `SetSize(width, height)` | Resize the picker popup |
| `Open()`, `Close()` | Manage the popup |
| `GetConfigValue()`, `SetConfigValue(data, fire?)` | Read or restore serialized color state |
| `Hex`, `Value`, `Transparency` | Current hex string, Color3 and transparency |

Callback arguments are `hex, color, transparency`.

### Keybind

| Method or field | Contract |
| --- | --- |
| `Set(key, fire?)` | Set the bound key or combination |
| `SetValue(data, fire?)` | Accept a key or `{ key, mode, modifiers }` |
| `SetMode(mode, fire?)` | Choose Always, Hold or Toggle |
| `GetState()` | Return the effective active state |
| `SetMenuVisibility(boolean)` | Show or hide mode choices |
| `SetMobileButton(boolean)`, `GetMobileButton()` | Request or read its mobile touch button |
| `SetText(text)` | Update the label and touch button text |
| `GetConfigValue()`, `SetConfigValue(data, fire?)` | Read or restore key, mode and modifier state |
| `Name`, `Mode`, `Active`, `Text`, `NoUI` | Binding state and shortcut panel visibility |

Always triggers on press. Hold passes true on press and false on release. Toggle passes its new state. `ChangedCallback(name, mode)` reports rebinding separately from action callbacks.

## Media controls

| Control | Methods |
| --- | --- |
| Image | `SetImage(source)`, `SetTitle(text)`, `SetSubtitle(text)`, `SetMeta(text)`, `SetHeight(pixels)`, `SetRectOffset(Vector2)`, `SetRectSize(Vector2)`, `SetRect(offset, size)`, `SetScaleType(value)`, `SetColor(Color3)`, `SetTransparency(number)` |
| Custom | `SetHeight(pixels)`, `SetInstance(instance)`. Read `Instance` |
| Viewport | `SetObject(instance, clone?)`, `SetCamera(camera?)`, `Focus()`, `SetZoom(number)`, `Zoom(multiplier)`, `Rotate(yawDelta, pitchDelta)`, `SetRotation(yaw, pitch)`, `LookAt(Vector3)`, `SetDistance(number)`, `GetDistance()`, `SetFieldOfView(number)`, `SetCameraCFrame(CFrame)`, `GetCameraCFrame()`, `SetInteractive(boolean)`, `SetHeight(pixels)` |
| Video | `SetVideo(source)`, `SetPlaying(boolean)`, `Play()`, `Pause()`, `SetLooped(boolean)`, `SetVolume(number)`, `Seek(seconds)`, `SetHeight(pixels)` |

Viewport angles are degrees. It clones objects by default. With `clone = false`, it reparents the original and restores its parent on replacement or destruction. Read `Object`, `WorldModel`, `Camera` and `Viewport`.

Image exposes `Source`, `Loaded` and `Error`. Use `OnLoaded(source)` and `OnError(message)` rather than waiting a fixed delay.

## Compatibility helpers

The library forwards these calls to its most recently created window: `SetDPIScale`, `SetFont`, `SetBackgroundImage`, `SetWatermark`, `SetWatermarkVisibility`, `CreateLoading`, `Toggle`, `MakeDraggable`, `MakeResizable`, `UpdateDependencyBoxes`, `UpdateNotificationPositions`, `SetNotifySide`, `SetCornerRadius`, `SetAlwaysOnTop`, `SetAnimations`, `SetCompact` and `SetSidebarWidth`. They require an existing window.

`AddDraggableMenu`, `AddDraggableLabel`, `AddDraggableImageButton`, `AddContextMenu` and `AddTooltip` use the active window.

| Library helper | Contract |
| --- | --- |
| `DropdownDivider(title)` | Return a divider entry for a dropdown options array |
| `Validate(values, defaults)` | Fill missing defaults recursively and return the target table |
| `UpdateSearch(text?)` | Filter the active window, retaining its query when omitted |
| `UpdateAddons(control)` | Refresh addon layout if the control supports it |
| `MakeBoxPopOut(section, options)` | Set Enabled, Before, After, PopOutWidth and MaxPopOutHeight |
| `GetIcon(name, size)`, `GetCustomIcon(name, size)` | Return icon asset metadata |
| `CreateIcon(parent, name, size, color)` | Create an ImageLabel using an icon |
| `ApplyIcon(image, name, rotation?)`, `ApplyLucideIcon(...)` | Apply an icon to an existing image. Return false if unavailable |
| `SetIconModule(provider)` | Set a provider exposing `GetAsset` before creating UI |
| `AddToRegistry(instance, propertySlots)` | Bind properties to active theme slots. Return a release function |
| `RemoveFromRegistry(instance)` | Remove those bindings |
| `UpdateColorsUsingRegistry()` | Refresh registered colors |
| `IsInsideFrame(frame, Vector2)`, `MouseIsOverFrame(frame)` | Test GUI bounds |
| `GetTextBounds(text, size, font)` | Return measured text width |
| `GetBetterColor(color, amount?)` | Shift brightness using the library theme mode |
| `GetLighterColor(color, fraction?)`, `GetDarkerColor(color, fraction?)` | Blend toward white or black. Default fraction is 0.1 |
| `GetKeyString(Enum.KeyCode)` | Return the display name |
| `MakeLine(frame, options?)` | Create a themed line using Size, Position, AnchorPoint, LayoutOrder and ZIndex |
| `AddBlank(frame, size?)` | Create a transparent spacer |
| `MakeCover(holder, side)` | Cover Left, Right, Top or Bottom half of a holder |
| `AddOutline(frame, color?, width?)` | Create a UIStroke |

For floating panels, dialogs, loading screens, notifications and cursor methods, use the [panel reference](panels.md). Profile and palette methods are listed in [profiles](configuration.md) and [appearance](appearance.md).
