import 'dart:ffi';
import 'dart:io';

import 'package:bixat_key_mouse/bixat_key_mouse.dart';
import 'package:ffi/ffi.dart';

/// Reads the real keyboard and mouse state back from the operating system.
abstract class OsInput {
  factory OsInput() {
    if (Platform.isWindows) return _WindowsInput();
    if (Platform.isLinux) return _LinuxInput();
    return _MacInput();
  }

  bool isKeyDown(UniversalKey key);

  /// Null when the OS cannot report the state of [button].
  bool? isButtonDown(MouseButton button);

  (int, int) get cursor;
}

final class _Point extends Struct {
  @Int32()
  external int x;
  @Int32()
  external int y;
}

class _WindowsInput implements OsInput {
  final _user32 = DynamicLibrary.open('user32.dll');
  late final _keyState = _user32
      .lookupFunction<Int16 Function(Int32), int Function(int)>(
        'GetAsyncKeyState',
      );
  late final _cursorPos = _user32
      .lookupFunction<
        Int32 Function(Pointer<_Point>),
        int Function(Pointer<_Point>)
      >('GetCursorPos');

  bool _down(int vk) => _keyState(vk) & 0x8000 != 0;

  @override
  bool isKeyDown(UniversalKey key) => _down(key.code);

  @override
  bool? isButtonDown(MouseButton button) => switch (button) {
    MouseButton.left => _down(0x01),
    MouseButton.right => _down(0x02),
    MouseButton.middle => _down(0x04),
    MouseButton.back => _down(0x05),
    MouseButton.forward => _down(0x06),
    _ => null,
  };

  @override
  (int, int) get cursor => using((arena) {
    final point = arena<_Point>();
    _cursorPos(point);
    return (point.ref.x, point.ref.y);
  });
}

class _LinuxInput implements OsInput {
  final _x11 = DynamicLibrary.open('libX11.so.6');
  late final _open = _x11
      .lookupFunction<
        Pointer<Void> Function(Pointer<Utf8>),
        Pointer<Void> Function(Pointer<Utf8>)
      >('XOpenDisplay');
  late final _close = _x11
      .lookupFunction<
        Int32 Function(Pointer<Void>),
        int Function(Pointer<Void>)
      >('XCloseDisplay');
  late final _keymap = _x11
      .lookupFunction<
        Int32 Function(Pointer<Void>, Pointer<Uint8>),
        int Function(Pointer<Void>, Pointer<Uint8>)
      >('XQueryKeymap');
  late final _keysym = _x11
      .lookupFunction<
        UnsignedLong Function(Pointer<Void>, UnsignedInt, Int32, Int32),
        int Function(Pointer<Void>, int, int, int)
      >('XkbKeycodeToKeysym');
  late final _root = _x11
      .lookupFunction<
        UnsignedLong Function(Pointer<Void>),
        int Function(Pointer<Void>)
      >('XDefaultRootWindow');
  late final _pointer = _x11
      .lookupFunction<
        Int32 Function(
          Pointer<Void>,
          UnsignedLong,
          Pointer<UnsignedLong>,
          Pointer<UnsignedLong>,
          Pointer<Int32>,
          Pointer<Int32>,
          Pointer<Int32>,
          Pointer<Int32>,
          Pointer<UnsignedInt>,
        ),
        int Function(
          Pointer<Void>,
          int,
          Pointer<UnsignedLong>,
          Pointer<UnsignedLong>,
          Pointer<Int32>,
          Pointer<Int32>,
          Pointer<Int32>,
          Pointer<Int32>,
          Pointer<UnsignedInt>,
        )
      >('XQueryPointer');

  /// A fresh connection is used per query so keymap changes are always seen.
  T _withDisplay<T>(T Function(Pointer<Void> display) body) {
    final display = _open(nullptr);
    if (display == nullptr) throw StateError('No X11 display');
    try {
      return body(display);
    } finally {
      _close(display);
    }
  }

  @override
  bool isKeyDown(UniversalKey key) => _withDisplay(
    (display) => using((arena) {
      final keys = arena<Uint8>(32);
      _keymap(display, keys);
      for (var keycode = 8; keycode < 256; keycode++) {
        if (keys[keycode >> 3] & (1 << (keycode & 7)) == 0) continue;
        for (var level = 0; level < 4; level++) {
          if (_keysym(display, keycode, 0, level) == key.code) return true;
        }
      }
      return false;
    }),
  );

  ({int x, int y, int mask}) _query() => _withDisplay(
    (display) => using((arena) {
      final window = arena<UnsignedLong>(2);
      final position = arena<Int32>(4);
      final mask = arena<UnsignedInt>();
      _pointer(
        display,
        _root(display),
        window,
        window + 1,
        position,
        position + 1,
        position + 2,
        position + 3,
        mask,
      );
      return (x: position[0], y: position[1], mask: mask.value);
    }),
  );

  @override
  bool? isButtonDown(MouseButton button) => switch (button) {
    MouseButton.left => _query().mask & (1 << 8) != 0,
    MouseButton.middle => _query().mask & (1 << 9) != 0,
    MouseButton.right => _query().mask & (1 << 10) != 0,
    _ => null,
  };

  @override
  (int, int) get cursor {
    final state = _query();
    return (state.x, state.y);
  }
}

final class _CGPoint extends Struct {
  @Double()
  external double x;
  @Double()
  external double y;
}

class _MacInput implements OsInput {
  static const _hidSystemState = 1;

  final _lib = DynamicLibrary.process();
  late final _key = _lib
      .lookupFunction<Bool Function(Int32, Uint16), bool Function(int, int)>(
        'CGEventSourceKeyState',
      );
  late final _button = _lib
      .lookupFunction<Bool Function(Int32, Uint32), bool Function(int, int)>(
        'CGEventSourceButtonState',
      );
  late final _create = _lib
      .lookupFunction<
        Pointer<Void> Function(Pointer<Void>),
        Pointer<Void> Function(Pointer<Void>)
      >('CGEventCreate');
  late final _location = _lib
      .lookupFunction<
        _CGPoint Function(Pointer<Void>),
        _CGPoint Function(Pointer<Void>)
      >('CGEventGetLocation');
  late final _release = _lib
      .lookupFunction<
        Void Function(Pointer<Void>),
        void Function(Pointer<Void>)
      >('CFRelease');

  late final _flags = _lib
      .lookupFunction<Uint64 Function(Int32), int Function(int)>(
        'CGEventSourceFlagsState',
      );

  /// The key state table does not list the right-hand modifiers, but the
  /// modifier flags have a separate bit for each (NX_DEVICER*KEYMASK).
  static const _rightModifierFlags = {
    UniversalKey.rightShift: 0x0004,
    UniversalKey.rightCommand: 0x0010,
    UniversalKey.rightAlt: 0x0040,
    UniversalKey.rightControl: 0x2000,
  };

  @override
  bool isKeyDown(UniversalKey key) {
    final flag = _rightModifierFlags[key];
    if (flag != null) return _flags(_hidSystemState) & flag != 0;
    return _key(_hidSystemState, key.code);
  }

  @override
  bool? isButtonDown(MouseButton button) => switch (button) {
    MouseButton.left => _button(_hidSystemState, 0),
    MouseButton.right => _button(_hidSystemState, 1),
    MouseButton.middle => _button(_hidSystemState, 2),
    MouseButton.back => _button(_hidSystemState, 3),
    MouseButton.forward => _button(_hidSystemState, 4),
    _ => null,
  };

  @override
  (int, int) get cursor {
    final event = _create(nullptr);
    final point = _location(event);
    _release(event);
    return (point.x.round(), point.y.round());
  }
}
