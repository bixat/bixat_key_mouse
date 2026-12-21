import 'package:bixat_key_mouse/bixat_key_mouse.dart';
import 'package:bixat_key_mouse/src/rust/api/bixat_key_mouse.dart';

/// Thrown when the operating system rejects simulated input, for example when
/// the macOS Accessibility permission is missing or Linux has no X11 display.
class BixatKeyMouseException implements Exception {
  const BixatKeyMouseException(this.message);

  final String message;

  @override
  String toString() => 'BixatKeyMouseException: $message';
}

/// Simulates keyboard and mouse input.
///
/// Call [initialize] once first. Every other method throws a
/// [BixatKeyMouseException] when the input could not be simulated.
class BixatKeyMouse {
  /// Loads the native library.
  static Future<void> initialize() async {
    await RustLib.init();
  }

  /// Presses [keys] in order, holds them for [duration], then releases them.
  ///
  /// This blocks the calling isolate for [duration].
  static void simulateKeyCombination({
    required List<UniversalKey> keys,
    Duration duration = const Duration(milliseconds: 100),
  }) => _guard(
    () => simulateKeyCombinationBase(
      keys: keys.map((key) => key.code).toList(),
      durationMs: BigInt.from(duration.inMilliseconds),
    ),
  );

  static void moveMouse({
    required int x,
    required int y,
    Coordinate coordinate = Coordinate.absolute,
  }) => _guard(() => moveMouseBase(x: x, y: y, coordinate: coordinate.index));

  /// With [Direction.press] the button stays down until it is released.
  static void pressMouseButton({
    required MouseButton button,
    Direction direction = Direction.press,
  }) => _guard(
    () =>
        pressMouseButtonBase(button: button.index, direction: direction.index),
  );

  static void enterText({required String text}) =>
      _guard(() => enterTextBase(text: text));

  /// With [Direction.press] the key stays down until it is released.
  ///
  /// Throws an [UnsupportedError] if the platform does not have [key].
  static void simulateKey({
    required UniversalKey key,
    Direction direction = Direction.press,
  }) =>
      _guard(() => simulateKeyBase(key: key.code, direction: direction.index));

  static void scrollMouse({
    required int distance,
    ScrollAxis axis = ScrollAxis.horizontal,
  }) => _guard(() => scrollMouseBase(distance: distance, axis: axis.index));

  static void _guard(void Function() action) {
    try {
      action();
    } on String catch (message) {
      // The Rust API reports its errors as plain strings.
      throw BixatKeyMouseException(message);
    }
  }
}
