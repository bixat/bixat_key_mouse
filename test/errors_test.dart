import 'package:bixat_key_mouse/bixat_key_mouse.dart';
import 'package:bixat_key_mouse/src/rust/frb_generated.dart' show RustLibApi;
import 'package:flutter_test/flutter_test.dart';

/// Fails every call the way the Rust side does when input is rejected.
class _FailingApi implements RustLibApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw 'no permission';
}

void main() {
  setUpAll(() => RustLib.initMock(api: _FailingApi()));

  final calls = <String, void Function()>{
    'moveMouse': () => BixatKeyMouse.moveMouse(x: 0, y: 0),
    'pressMouseButton': () =>
        BixatKeyMouse.pressMouseButton(button: MouseButton.left),
    'scrollMouse': () => BixatKeyMouse.scrollMouse(distance: 1),
    'enterText': () => BixatKeyMouse.enterText(text: 'a'),
    'simulateKey': () => BixatKeyMouse.simulateKey(key: UniversalKey.a),
    'simulateKeyCombination': () =>
        BixatKeyMouse.simulateKeyCombination(keys: [UniversalKey.a]),
  };
  calls.forEach((name, call) {
    test('$name reports native errors', () {
      expect(
        call,
        throwsA(
          isA<BixatKeyMouseException>().having(
            (e) => e.message,
            'message',
            'no permission',
          ),
        ),
      );
    });
  });
}
