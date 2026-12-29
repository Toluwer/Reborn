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

## Test locally

Use Lune for the checks that run outside Roblox.

```sh
lune run tests/themes.luau
lune run tests/theme-picker.luau
lune run tests/profile-store.luau
lune run tests/key-verifier.luau
lune run tests/background-sampler.luau
lune run tests/media.luau
```

The video import test needs FFmpeg. The source report runs with Node.js.

```sh
node tests/video-import.mjs
node tests/code-quality.mjs
```

## Test in Roblox

Load a fresh copy of Reborn for each check. Each test module below returns a function. Call it with the library, then unload the test UI. Tests that simulate clicks need a runtime with `firesignal`.

| Module | Coverage |
| --- | --- |
| [interactions](../tests/interactions.luau) | Controls, popups, dialogs and cleanup |
| [visual-layout](../tests/visual-layout.luau) | Alignment and scaling |
| [title-logo](../tests/title-logo.luau) | Title spacing, device layouts and long names |
| [dropdown-pool](../tests/dropdown-pool.luau) | Long lists, search and recycled rows |
| [profiles](../tests/profiles.luau) | Restoring values and callback order |
| [theme-controls](../tests/theme-controls.luau) | Live theme changes |
| [key-window](../tests/key-window.luau) | Device selection, copying, timeouts and startup |

## Benchmarks

Run `lune run tests/benchmark-themes.luau` for theme changes. Run [benchmark-dropdown](../tests/benchmark-dropdown.luau) on a Roblox client for menu creation, ten value changes and the number of UI objects. Compare runs on the same client and viewport.
