## 1.1.0

* **Fixed**
  * New installs failing in `initialize()` with a `flutter_rust_bridge` version mismatch
  * Windows and Linux: `simulateKey` and `simulateKeyCombination` sending the wrong keys or nothing
  * Windows: wrong key codes for symbol keys (`minus`, `equal`, `quote`, `comma`, ...)
  * `MouseButton.middle`, `back`, `forward` and the scroll buttons triggering a different button
  * `Direction.press` releasing the key immediately; it is now held until `Direction.release`
  * Mouse double-clicks on macOS being sent as two single clicks

* **Behavior changes**
  * `UniversalKey.delete` is now Backspace on Windows and Linux, as it already was on macOS. Use `UniversalKey.forwardDelete` for the Delete key
  * `UniversalKey.function` is reported as unsupported on Windows and Linux
  * Input the operating system rejects now throws a `BixatKeyMouseException` instead of being ignored
  * Android and iOS, which never worked, are no longer declared as supported

* **Testing**
  * CI now verifies simulated input against the real keyboard and mouse state on macOS, Windows and Linux
  * Added a key testing tab to the example app

## 1.0.3

* **Enhanced Key Mapping System**
  * Added comprehensive key mappings for all platforms (macOS, Windows, Linux)
  * Added 47 new key mappings for macOS (total: 103 keys)
  * Added 39 new key mappings for Windows (total: 95 keys)
  * Added 39 new key mappings for Linux (total: 95 keys)

* **New Key Support**
  * All symbol keys (equal, minus, brackets, quote, semicolon, backslash, comma, slash, period, grave)
  * All numpad digit keys (numPad0-9)
  * All modifier keys (leftShift, leftAlt, rightShift, rightAlt, capsLock, function)
  * Extended function keys (F13-F20 for macOS)
  * Navigation keys (home, end, pageUp, pageDown, help, forwardDelete)
  * Media keys (volumeUp, volumeDown, mute)

* **Documentation**
  * Completely revamped README with comprehensive examples
  * Added detailed API reference
  * Added platform-specific key code usage examples
  * Improved code examples and usage patterns

## 1.0.2

* Adds `simulateKeyCombination` method for combo keys
* Renamed `Axis` to `ScrollAxis`

## 1.0.1

* Adds `scrollMouse` method to the plugin
* Adds more enums
* Support desktop platforms keyboard keys

## 1.0.0

* Refactor plugin using `Flutter Rust Bridge`
* Complete rewrite with Rust backend
* Improved performance and reliability

## 0.0.3

* Add `MouseButton` enum support

## 0.0.2

* Fix `Failed to load dynamic library` bug

## 0.0.1

* Initial implementation
* Basic mouse and keyboard simulation