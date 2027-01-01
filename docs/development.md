# Development

[All guides](README.md) | [Source](../lib) | [Tests](../tests)

## Build

Edit the modules in `lib`. Register new modules in [lib/init.luau](../lib/init.luau). The build script reads those imports and writes [src/Reborn.luau](../src/Reborn.luau).

Run from the repository root with Node.js.

```sh
node tools/build.mjs
node tools/build.mjs --check
```

The second command compares the bundle with a fresh build without writing files.

## Source structure

| Module | Responsibility |
| --- | --- |
| `init` | Dependencies, library cleanup and API installation |
| `Core` | Services, instance creation, numeric helpers, text measurement and cleanup reporting |
| `Window` | Window construction, visibility, resizing and device transition |
| `WindowChrome` | Caption buttons and panel dividers |
| `WindowTabs` | Desktop tab canvas, mobile tab strip, selection indicator and swipe input |
| `Navigation`, `NavigationTools` | Tab pages, sections, collapse and pop-out behavior |
| `Widget` | Independent floating control containers |
| `ComponentContext`, `Components/Controls` | Shared control setup and factory installation |
| `Lifecycle`, `InputRouter`, `Popovers` | Control registration, connections, input and popup lifetimes |
| `Config`, `ProfileStore`, `ThemeManager` | Profile and palette persistence |
| `Media`, `ImageDecoder`, `GifDecoder`, `BackgroundSampler` | Local media loading, decoding and sampling |
| `Components` | Individual controls and editors |

Source locals use camelCase. Roblox service names and existing public APIs keep their capitalization. Define dependencies and state before feature functions, keep UI callbacks focused on coordination, and use the owning lifecycle for teardown. Do not edit the generated bundle directly.

Use StyLua with the repository's `.stylua.toml` for four-space indentation, double quotes and 120-column formatting.

```sh
stylua --verify lib examples
stylua --check lib examples
```

The formatter is a development tool. It adds no runtime dependency.

## Test locally

Use Lune for the checks that run outside Roblox.

```sh
lune run tests/themes.luau
lune run tests/theme-picker.luau
lune run tests/profile-store.luau
lune run tests/key-verifier.luau
lune run tests/background-sampler.luau
lune run tests/media.luau
lune run tests/window-toggle.luau
lune run tests/window-tabs.luau
lune run tests/cleanup-reporting.luau
```

The video import test needs FFmpeg. The source report runs with Node.js.

```sh
node tests/video-import.mjs
node tests/code-quality.mjs
node tests/documentation.mjs
```

## Test in Roblox

Load a fresh copy of Reborn for each check. Each test module below returns a function. Call it with the library, then unload the test UI. Several tests call firesignal. If the executor exposes a nonfunctional stub, those calls do not prove that a button worked. Use real input or invoke the test UI's connected Luau callbacks with an explicit test adapter. Callback invocation tests wiring and behavior, not physical input delivery.

| Module | Coverage |
| --- | --- |
| [interactions](../tests/interactions.luau) | Controls, popups, dialogs and cleanup |
| [visual-layout](../tests/visual-layout.luau) | Alignment and scaling |
| [title-icon](../tests/title-icon.luau) | Title spacing, device layouts and long names |
| [dropdown-pool](../tests/dropdown-pool.luau) | Long lists, search and recycled rows |
| [profiles](../tests/profiles.luau) | Restoring values and callback order |
| [theme-controls](../tests/theme-controls.luau) | Live theme changes |
| [key-window](../tests/key-window.luau) | Device selection, copying, timeouts and startup |
| [device-selector](../tests/device-selector.luau) | Device choices, live previews and toggle alignment |
| [section-popout-button](../tests/section-popout-button.luau) | Optional header button, pop-out and dock behavior |
| [widget-sizing](../tests/widget-sizing.luau) | Width, fixed and automatic height, collapse and overflow |
| [sidebar-pill](../tests/sidebar-pill.luau) | Sidebar sizing and minimized restore pill |
| [popout-search](../tests/popout-search.luau) | Detached sections and search visibility |

`tests/documentation.mjs` checks local documentation links, the punctuation rules and coverage of public method names from source. It needs `luau-ast` on PATH, or set LUAU_AST to the executable path. Method coverage does not replace review of argument types, defaults or return values.

For appearance checks, compare the previous bundle and changed bundle on the same client and viewport. Check desktop and mobile, one and two columns, theme values, dimensions, text and visibility. Test collapse interruptions, device selection, hiding, destruction and repeated loading separately. Parsing and compilation alone do not verify those behaviors.

## Benchmarks

Run `lune run tests/benchmark-themes.luau` for theme changes. Run [benchmark-dropdown](../tests/benchmark-dropdown.luau) on a Roblox client for menu creation, ten value changes and the number of UI objects. Compare runs on the same client and viewport.
