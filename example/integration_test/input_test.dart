// Sends REAL keyboard and mouse input to the machine it runs on. It is meant
// for CI; do not use the computer while it runs locally.
import 'dart:io';

import 'package:bixat_key_mouse/bixat_key_mouse.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'os_input.dart';

Future<bool> eventually(bool Function() condition) async {
  final watch = Stopwatch()..start();
  while (watch.elapsedMilliseconds < 500) {
    if (condition()) return true;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  return condition();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final os = OsInput();

  setUpAll(() async {
    // The test window can receive the simulated keys itself, and the test
    // binding asserts on real key events. The state is read from the OS, so
    // the window can ignore them.
    binding.platformDispatcher.onKeyData = (_) => true;
    SystemChannels.keyEvent.setMessageHandler(null);
    await BixatKeyMouse.initialize();
  });

  test('every supported key is held by press and freed by release', () async {
    // Caps Lock and Fn are toggles/firmware keys: macOS reports no key state.
    final skipped = Platform.isMacOS
        ? {UniversalKey.capsLock, UniversalKey.function}
        : <UniversalKey>{};
    final failures = <String>[];
    for (final key in KeyCodeUtils.getSupportedKeys()) {
      if (skipped.contains(key)) continue;
      try {
        BixatKeyMouse.simulateKey(key: key, direction: Direction.press);
        // Long enough for an unwanted automatic release to show up.
        await Future<void>.delayed(const Duration(milliseconds: 30));
        if (!await eventually(() => os.isKeyDown(key))) {
          failures.add('${key.name}: not down after press');
        }
        BixatKeyMouse.simulateKey(key: key, direction: Direction.release);
        if (!await eventually(() => !os.isKeyDown(key))) {
          failures.add('${key.name}: still down after release');
        }
      } catch (e) {
        failures.add('${key.name}: $e');
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('a modifier stays held while another key is clicked', () async {
    BixatKeyMouse.simulateKey(key: UniversalKey.leftShift);
    BixatKeyMouse.simulateKey(key: UniversalKey.a, direction: Direction.click);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final held = os.isKeyDown(UniversalKey.leftShift);
    BixatKeyMouse.simulateKey(
      key: UniversalKey.leftShift,
      direction: Direction.release,
    );
    expect(held, isTrue);
    expect(await eventually(() => !os.isKeyDown(UniversalKey.leftShift)), true);
  });

  test('a key combination releases every key', () async {
    const keys = [UniversalKey.leftControl, UniversalKey.leftShift];
    BixatKeyMouse.simulateKeyCombination(keys: keys);
    for (final key in keys) {
      expect(await eventually(() => !os.isKeyDown(key)), isTrue);
    }
  });

  test('the mouse moves to absolute and relative positions', () async {
    BixatKeyMouse.moveMouse(x: 200, y: 210);
    expect(await eventually(() => os.cursor == (200, 210)), isTrue);
    // Windows scales relative moves by the user's mouse speed.
    if (Platform.isWindows) return;
    BixatKeyMouse.moveMouse(x: 30, y: 20, coordinate: Coordinate.relative);
    expect(await eventually(() => os.cursor == (230, 230)), isTrue);
  });

  for (final button in MouseButton.values.take(5)) {
    test('mouse button ${button.name} presses the right button', () async {
      if (os.isButtonDown(button) == null) return;
      BixatKeyMouse.moveMouse(x: 200, y: 210);
      BixatKeyMouse.pressMouseButton(button: button);
      final down = await eventually(() => os.isButtonDown(button)!);
      BixatKeyMouse.pressMouseButton(
        button: button,
        direction: Direction.release,
      );
      expect(down, isTrue);
      expect(await eventually(() => !os.isButtonDown(button)!), isTrue);
    });
  }

  test('scrolling and text input do not fail', () {
    for (final axis in ScrollAxis.values) {
      BixatKeyMouse.scrollMouse(distance: 1, axis: axis);
    }
    BixatKeyMouse.enterText(text: 'Hello');
  });
}
