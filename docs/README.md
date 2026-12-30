# Reborn 0.15.3

[Quick start](../README.md#quick-start) | [Examples](../examples/README.md) | [Source](../lib)

## Installation

Run the loader once at the top of your script. Your executor needs `game:HttpGet` and `loadstring`.

```luau
local url = "https://raw.githubusercontent.com/Toluwer/Reborn/main/src/Reborn.luau"
local Reborn = loadstring(game:HttpGet(url))()
```

The URL tracks `main`. To pin a build, replace `main` with the full commit hash you tested. If your executor caches an older build, append `"?t=" .. DateTime.now().UnixTimestampMillis` to the URL. Check `Reborn.Version` after loading.

Reborn loads Lucide icons automatically. For a custom icon provider, call `Reborn:SetIconModule(provider)` before creating a window. The provider must expose `GetAsset`.

## Guides

| Guide | What it covers |
| --- | --- |
| [Windows](windows.md) | Device selection, tabs, columns, search and dialogs |
| [Controls](components.md) | Values, callbacks, dropdowns, shortcuts and dependencies |
| [Profiles](configuration.md) | Saving, restoring, autoload and JSON |
| [Appearance](appearance.md) | Themes, color selection, backgrounds and video import |
| [Widgets](widgets.md) | Floating controls, visibility and cleanup |
| [Key windows](key-system.md) | Provider links, verification and delayed startup |
| [Development](development.md) | Source layout, builds, tests and benchmarks |

## Runtime support

| Feature | What it needs |
| --- | --- |
| Windows and widgets | Reborn tries `gethui()`, `CoreGui`, then `PlayerGui`. Pass `Parent` to choose a container. |
| Profiles on disk | `readfile`, `writefile` and `isfile`. Without them, profiles stay in memory for the loaded library. |
| Images and backgrounds | Bundled photos and image bytes use `writefile` and `getcustomasset` or `getsynasset` for the runtime cache. |
| Provider links | `setclipboard` or `toclipboard`. Without either, the user can copy the selected text. |
| HTTPS key checks | `request` or `http_request` for the built-in HTTPS verifier. |

## Reading the examples

Each guide starts with `Reborn` already loaded. Run the snippets on a page in order unless the text gives an alternative. Use `window:Destroy()` to remove one window or `Reborn:Unload()` to remove every window and widget created by that library instance.
