# Platform Key Mappings

How the 111 `UniversalKey` values map to native key codes. The full tables are in [`lib/src/enums.dart`](lib/src/enums.dart).

| Platform | Code type | Supported keys |
| -------- | --------- | -------------- |
| macOS    | Virtual key codes (`kVK_*`) | 111 |
| Windows  | Virtual-key codes (`VK_*`)  | 110 (no `function`) |
| Linux    | X11 keysyms (`XK_*`)        | 110 (no `function`) |

Check a key at runtime with `key.isSupported`. Using an unsupported key throws an `UnsupportedError`.

## Platform differences

- **`delete` / `forwardDelete`**: `delete` is Backspace and `forwardDelete` is Delete on every platform.
- **`function` (Fn)**: only exists on macOS, where it is handled by the keyboard's firmware and cannot be simulated reliably. Avoid it in automation.
- **`numPadEnter`**: Windows has one virtual key for both Enter keys, so it behaves like `returnKey` there.
- **`leftCommand` / `rightCommand`**: the Windows key on Windows and Super on Linux. Use `leftControl` for shortcuts such as copy and paste on those platforms.
- **Symbols on Windows**: the `VK_OEM_*` codes describe positions on a US layout and may type other characters on other layouts.
- **Numpad digits on Linux**: they act as navigation keys while Num Lock is off, like on a physical keyboard.
- **F13-F20**: available everywhere, but many apps ignore them.
