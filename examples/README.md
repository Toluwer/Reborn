# Examples

[Installation](../docs/README.md#installation) | [API guides](../docs/README.md)

Run any of these files directly in your executor. Each loads Reborn from `main`. Windows prompt for Desktop or Mobile. Widgets open immediately.

| File | Try this |
| --- | --- |
| [basic.luau](basic.luau) | Drag Brightness. Turn Enabled off and back on. Open Settings to save the result. |
| [mobile-actions.luau](mobile-actions.luau) | Choose Mobile. Tap Turn, toggle Mark and hold Run. On desktop, use C, V and Left Shift. |
| [widgets.luau](widgets.luau) | Press K to collapse the floating panel. Reset restores the initial controls. |
| [backgrounds.luau](backgrounds.luau) | Choose an image and compare window and widget backgrounds. |
| [key-window.luau](key-window.luau) | Open Freemium and copy a provider link. Preview mode sends no keys. |

## Start after verification

[key.luau](key.luau) returns a function that takes `reborn` and a table with `Title`, `Providers`, `Start` and either `Endpoint` or `Verify`. Reborn calls `Start(window, session)` only after the key passes.

[Configure the verifier](../docs/key-system.md#verification)

[Control options](../docs/control-options.md) | [API reference](../docs/api.md) | [Panels](../docs/panels.md)
