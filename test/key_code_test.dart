import 'package:bixat_key_mouse/bixat_key_mouse.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final platforms = <String, PlatformKeyCode>{
    'macOS': MacOSKeyCode(),
    'Windows': WindowsKeyCode(),
    'Linux': LinuxKeyCode(),
  };

  group('Windows symbols use OEM virtual-key codes', () {
    const expected = {
      UniversalKey.semicolon: 0xBA,
      UniversalKey.equal: 0xBB,
      UniversalKey.comma: 0xBC,
      UniversalKey.minus: 0xBD,
      UniversalKey.period: 0xBE,
      UniversalKey.slash: 0xBF,
      UniversalKey.grave: 0xC0,
      UniversalKey.leftBracket: 0xDB,
      UniversalKey.backslash: 0xDC,
      UniversalKey.rightBracket: 0xDD,
      UniversalKey.quote: 0xDE,
    };
    expected.forEach((key, code) {
      test(key.name, () => expect(WindowsKeyCode().getKeyCode(key), code));
    });
  });

  test('delete is Backspace on every platform', () {
    expect(MacOSKeyCode().getKeyCode(UniversalKey.delete), 0x33);
    expect(WindowsKeyCode().getKeyCode(UniversalKey.delete), 0x08);
    expect(LinuxKeyCode().getKeyCode(UniversalKey.delete), 0xFF08);
  });

  test('forwardDelete is Delete on every platform', () {
    expect(MacOSKeyCode().getKeyCode(UniversalKey.forwardDelete), 0x75);
    expect(WindowsKeyCode().getKeyCode(UniversalKey.forwardDelete), 0x2E);
    expect(LinuxKeyCode().getKeyCode(UniversalKey.forwardDelete), 0xFFFF);
  });

  test('function is only supported on macOS', () {
    expect(MacOSKeyCode().isKeySupported(UniversalKey.function), isTrue);
    for (final platform in [WindowsKeyCode(), LinuxKeyCode()]) {
      expect(platform.isKeySupported(UniversalKey.function), isFalse);
      expect(
        () => platform.getKeyCode(UniversalKey.function),
        throwsUnsupportedError,
      );
    }
  });

  platforms.forEach((name, platform) {
    test('$name: distinct keys have distinct codes', () {
      final seen = <int, UniversalKey>{};
      for (final key in UniversalKey.values.where(platform.isKeySupported)) {
        // Windows has a single virtual key for both Enter keys.
        if (name == 'Windows' && key == UniversalKey.numPadEnter) continue;
        final code = platform.getKeyCode(key);
        expect(seen[code], isNull, reason: '$key and ${seen[code]} collide');
        seen[code] = key;
      }
    });

    test('$name: codes map back to their key', () {
      for (final key in UniversalKey.values.where(platform.isKeySupported)) {
        if (name == 'Windows' && key == UniversalKey.numPadEnter) continue;
        expect(platform.getUniversalKey(platform.getKeyCode(key)), key);
      }
    });
  });
}
